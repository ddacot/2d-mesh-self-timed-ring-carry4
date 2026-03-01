`timescale 1ns / 1ps
//==============================================================================
// str_top.v
//
// Top-level: 2D STR mesh + health-aware entropy servo.
// Override mux lives here on the ctrl bus - servo module stays clean.
//
// Changes:
//   - Updated str_2d_mesh_lattice instantiation for new PDL / noise / excited
//     ports.  PDL sel, PDL per-node enable, and noise_en are driven from the
//     existing sw_* control signals (override path) or tied to sensible
//     defaults on the auto path.
//   - mesh_excited bus is XOR-folded and OR'd with the primary entropy path
//     inside the servo for additional jitter extraction.
//   - mesh_taps_raw exposed on debug output for diagnostics.
//   - Added dynamic mesh sizing: sw_active_cols / sw_active_rows control how
//     many nodes participate at runtime.  Inactive nodes are held in reset
//     (INIT_VAL) and masked out of all entropy / debug paths.
//==============================================================================

module str_top #(
    parameter STR_LEN_MAX  = 32,
    parameter MESH_COLS    = 9,
    parameter MESH_ROWS    = 9,
    parameter MESH_NODES   = MESH_COLS * MESH_ROWS,
    parameter PDL_NUM_TAPS = 3,
    parameter ACCUM_W      = 10,
    parameter BIAS_THR     = 64,
    parameter MIN_LENGTH   = 3,
    parameter INIT_TOKENS  = 1,
    parameter INIT_LENGTH  = 5,
    parameter SETTLE_W     = 4,
    parameter ENSURE_BUBBLE= 1,

    // 90B health test parameters
    parameter RCT_MAX_RUN       = 20,
    parameter RCT_NEAR_HIT_THR  = 15,
    parameter APT_WINDOW_SIZE   = 1024,
    parameter APT_CUTOFF        = 598,
    parameter APT_NEAR_HIT_THR  = 449,
    parameter OBS_INTERVAL_BITS = 16,
    parameter NEAR_HIT_WARN_THR = 50,
    parameter NEAR_HIT_BAD_THR  = 200,

    // Health-aware servo tuning
    parameter DITHER_STEP    = 1,
    parameter EMERGENCY_STEP = 3
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        enable,

    // --- Software override interface ---
    input  wire                      sw_override,
    input  wire                      sw_enable,
    input  wire [7:0]                sw_pdl_sel,
    input  wire                      sw_noise_en,
    input  wire [7:0]                sw_ring_length,
    input  wire [STR_LEN_MAX-1:0]   sw_str_init_pattern,
    input  wire [STR_LEN_MAX-1:0]   sw_pdl_en,

    // --- Mesh-specific override controls ---
    input  wire [MESH_NODES-1:0]    sw_mesh_init_state,
    input  wire [MESH_NODES-1:0]    sw_mesh_pdl_en,

    // --- Dynamic mesh dimensions (runtime) ---
    input  wire [3:0]               sw_active_cols,       // Active columns (1 to MESH_COLS)
    input  wire [3:0]               sw_active_rows,       // Active rows    (1 to MESH_ROWS)

    // --- Phase target ---
    input  wire signed [ACCUM_W:0] sw_phase_target,

    input  wire [4:0] TAP_A_IDX,
    input  wire [4:0] TAP_B_IDX,

    // --- Entropy output ---
    output wire        entropy_bit,
    output wire        entropy_valid,

    // --- Health status ---
    output wire        health_ok,
    output wire [1:0]  entropy_level,
    output wire        rct_fail,
    output wire        apt_fail,

    // --- Debug / observability ---
    output wire [MESH_NODES-1:0]  ring_taps,
    output wire [MESH_NODES-1:0]  ring_taps_raw,
    output wire [MESH_NODES-1:0]  ring_excited,
    output wire                   excited_xor,
    output wire [MESH_NODES-1:0]  node_active_o,         // Active mask for debug
    output wire [7:0]             dbg_ring_length,
    output wire [7:0]             dbg_token_count,
    output wire [2:0]             dbg_servo_state,
    output wire                   dbg_phase_lead,
    output wire                   dbg_dither_active,
    output wire signed [ACCUM_W:0] dbg_phase_acc
);

    // =========================================================================
    // Servo auto outputs (active when sw_override = 0)
    // =========================================================================
    wire [7:0]              auto_ring_length;
    wire [7:0]              auto_token_count;
    wire [STR_LEN_MAX-1:0]  auto_str_init;
    wire                    auto_str_enable;

    wire [7:0] auto_len_ctrl = auto_ring_length;

    // =========================================================================
    // STR 256-bit control bus - muxed at this level
    // =========================================================================
    wire [255:0] ctrl;

    assign ctrl[0]     = sw_override;
    assign ctrl[1]     = sw_override ? sw_enable : auto_str_enable;
    assign ctrl[9:2]   = sw_pdl_sel;
    assign ctrl[10]    = sw_noise_en;

    wire [7:0] sw_len_ctrl = sw_ring_length[7:0];
    assign ctrl[18:11] = sw_override ? sw_len_ctrl : auto_len_ctrl;

    assign ctrl[29:19] = sw_phase_target;
    assign ctrl[31:30] = 2'd0;

    assign ctrl[63:32] = sw_override ? sw_str_init_pattern : auto_str_init;
    assign ctrl[95:64] = sw_pdl_en;
    assign ctrl[255:96] = 160'd0;

    // =========================================================================
    // Dynamic mesh sizing - build per-node active mask
    // =========================================================================
    // Clamp inputs to valid range [1, MESH_MAX] so out-of-range values
    // don't disable the entire mesh or wrap around.
    wire [3:0] active_cols_clamped;
    wire [3:0] active_rows_clamped;

    assign active_cols_clamped = (ctrl[18:15] < 4'd1)           ? 4'd1           :
                                 (ctrl[18:15] > MESH_COLS[3:0]) ? MESH_COLS[3:0] :
                                  ctrl[18:15];

    assign active_rows_clamped = (ctrl[14:11] < 4'd1)           ? 4'd1           :
                                 (ctrl[14:11] > MESH_ROWS[3:0]) ? MESH_ROWS[3:0] :
                                  ctrl[14:11];

    // Combinational mask: node at (row, col) is active when
    //   row < active_rows_clamped  AND  col < active_cols_clamped.
    // Nodes outside the active rectangle are held in reset by the mesh.
    reg [MESH_NODES-1:0] node_active;
    integer r, c;
    always @(*) begin
        for (r = 0; r < MESH_ROWS; r = r + 1)
            for (c = 0; c < MESH_COLS; c = c + 1)
                node_active[r * MESH_COLS + c] = (r[3:0] < active_rows_clamped) &&
                                                  (c[3:0] < active_cols_clamped);
    end

    assign node_active_o = node_active;

    // =========================================================================
    // Mesh control muxing
    // =========================================================================
    wire mesh_enable = ctrl[1];

    wire [MESH_NODES-1:0] mesh_init;
    assign mesh_init = sw_override ? sw_mesh_init_state : {MESH_NODES{1'b0}};

    // Per-node PDL enable: AND with node_active so disabled nodes bypass PDL.
    wire [MESH_NODES-1:0] mesh_pdl_en;
    assign mesh_pdl_en = (sw_override ? sw_mesh_pdl_en : {MESH_NODES{1'b1}}) & node_active;

    // Per-node enable: global mesh_enable gated by the active mask.
    // Inactive nodes receive enable=0 → held at INIT_VAL inside the C-element.
    wire [MESH_NODES-1:0] mesh_node_en;
    assign mesh_node_en = {MESH_NODES{mesh_enable}} & node_active;

    wire [7:0] mesh_pdl_sel = ctrl[9:2];
    wire       mesh_noise   = ctrl[10];

    // =========================================================================
    // 2-D STR mesh (maximum size, runtime-masked)
    // =========================================================================
    wire [MESH_NODES-1:0] sout;
    wire [MESH_NODES-1:0] sout_raw;
    wire [MESH_NODES-1:0] sout_excited;

    str_2d_mesh_lattice #(
        .COLS         (MESH_COLS),
        .ROWS         (MESH_ROWS),
        .PDL_NUM_TAPS (PDL_NUM_TAPS)
    ) u_mesh (
        .enable        (mesh_node_en),
        .INIT_STATE    (mesh_init),

        // PDL control
        .pdl_sel       (mesh_pdl_sel),
        .pdl_en        (mesh_pdl_en),
        .noise_en      (mesh_noise),

        // Outputs
        .mesh_taps     (sout),
        .mesh_taps_raw (sout_raw),
        .mesh_excited  (sout_excited)
    );

    // =========================================================================
    // Masked outputs - inactive nodes zeroed out
    // =========================================================================
    wire [MESH_NODES-1:0] sout_masked         = sout         & node_active;
    wire [MESH_NODES-1:0] sout_raw_masked     = sout_raw     & node_active;
    wire [MESH_NODES-1:0] sout_excited_masked = sout_excited & node_active;

    // =========================================================================
    // Excitement XOR-fold (only active nodes contribute)
    // =========================================================================
    assign excited_xor = ^sout_masked;

    // =========================================================================
    // Health-aware entropy servo
    //
    // Fed with masked tap bus so only active nodes contribute to phase
    // detection and carry-XOR mixing.
    // =========================================================================
    meta_driver #(
        .STR_LEN_MAX       (STR_LEN_MAX),
        .ACCUM_W           (ACCUM_W),
        .BIAS_THR          (BIAS_THR),
        .MIN_LENGTH        (MIN_LENGTH),
        .INIT_TOKENS       (INIT_TOKENS),
        .INIT_LENGTH       (INIT_LENGTH),
        .SETTLE_W          (SETTLE_W),
        .ENSURE_BUBBLE     (ENSURE_BUBBLE),
        .RCT_MAX_RUN       (RCT_MAX_RUN),
        .RCT_NEAR_HIT_THR  (RCT_NEAR_HIT_THR),
        .APT_WINDOW_SIZE   (APT_WINDOW_SIZE),
        .APT_CUTOFF        (APT_CUTOFF),
        .APT_NEAR_HIT_THR  (APT_NEAR_HIT_THR),
        .OBS_INTERVAL_BITS  (OBS_INTERVAL_BITS),
        .NEAR_HIT_WARN_THR  (NEAR_HIT_WARN_THR),
        .NEAR_HIT_BAD_THR   (NEAR_HIT_BAD_THR),
        .DITHER_STEP        (DITHER_STEP),
        .EMERGENCY_STEP     (EMERGENCY_STEP)
    ) u_servo (
        .clk              (clk),
        .rst_n            (rst_n),
        .enable           (enable),

        .tap_a            (sout_masked[TAP_A_IDX]),
        .tap_b            (sout_masked[TAP_B_IDX]),

        .TAP_A_IDX        (TAP_A_IDX),
        .TAP_B_IDX        (TAP_B_IDX),

        .str_carry_o      (sout_masked),

        .sw_phase_target  (sw_phase_target),

        .entropy_bit      (entropy_bit),
        .entropy_valid    (entropy_valid),

        .ring_length      (auto_ring_length),
        .token_count      (auto_token_count),
        .str_init_pattern (auto_str_init),
        .str_enable       (auto_str_enable),

        .health_ok        (health_ok),
        .entropy_level    (entropy_level),
        .rct_fail         (rct_fail),
        .apt_fail         (apt_fail),

        .phase_lead       (dbg_phase_lead),
        .servo_state_o    (dbg_servo_state),
        .dither_active    (dbg_dither_active),
        .dbg_phase_acc    (dbg_phase_acc)
    );

    // =========================================================================
    // Debug / observability (all masked to active region)
    // =========================================================================
    assign ring_taps       = sout_masked;
    assign ring_taps_raw   = sout_raw_masked;
    assign ring_excited    = sout_excited_masked;
    assign dbg_ring_length = sw_override ? sw_ring_length : auto_ring_length;
    assign dbg_token_count = sw_override ? 8'd0           : auto_token_count;

endmodule