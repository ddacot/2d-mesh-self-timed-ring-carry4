`timescale 1ns / 1ps
//==============================================================================
// Module: pdl_delay_line
// Description: Programmable Delay Line using cascaded LUT buffers.
//   The 8-bit `sel` input controls which tap of the delay chain is used.
//   Each tap adds one LUT-pair (double-inversion buffer) of delay.
//   sel=0 bypasses the chain entirely; sel=N routes through N buffer stages.
//==============================================================================
(* DONT_TOUCH = "yes" *)
module pdl_delay_line #(
    parameter NUM_TAPS = 8     // Maximum number of delay stages (matches 8-bit sel)
)(
    input  wire       sig_in,
    input  wire [7:0] sel,       // Delay tap select (0 = bypass, 1..NUM_TAPS = delayed)
    input  wire       noise_en,  // Enable noise-coupling inverter pair
    output wire       sig_out
);

    // =========================================================================
    // Delay chain: each stage is a double-inversion (identity) buffer
    // that the tools cannot optimize away due to DONT_TOUCH.
    // =========================================================================
    (* KEEP = "TRUE", DONT_TOUCH = "yes" *) wire [NUM_TAPS:0] chain;

    assign chain[0] = sig_in;

    genvar t;
    generate
        for (t = 0; t < NUM_TAPS; t = t + 1) begin : delay_stage
            // Double inversion = buffer with real propagation delay
            (* KEEP = "TRUE", DONT_TOUCH = "yes" *) wire inv1, inv2;
            assign inv1 = ~chain[t];
            assign inv2 = ~inv1;
            assign chain[t+1] = inv2;
        end
    endgenerate

    // =========================================================================
    // Noise injection: additional inverter pair placed near the delay chain.
    // When noise_en is active, this pair toggles with the signal, coupling
    // switching noise into the local power rail to amplify jitter.
    // =========================================================================
    generate
        if (1) begin : noise_coupling
            (* KEEP = "TRUE", DONT_TOUCH = "yes" *) wire noise_inv1, noise_inv2;
            assign noise_inv1 = noise_en ? ~sig_in : 1'b0;
            assign noise_inv2 = noise_en ? ~noise_inv1 : 1'b0;
            // noise_inv2 is intentionally unused - it exists only to
            // create switching activity on the local power grid.
        end
    endgenerate

    // =========================================================================
    // Tap select mux: pick the desired chain tap.
    // Clamped so sel > NUM_TAPS maps to the maximum delay.
    // =========================================================================
    wire [7:0] sel_clamped = (sel > NUM_TAPS[7:0]) ? NUM_TAPS[7:0] : sel;

    // Use a LUT-based mux tree (the generate creates a priority mux which
    // synthesises into LUTs; for small NUM_TAPS this is fine).
    reg sig_muxed;
    integer idx;
    always @(*) begin
        sig_muxed = chain[0]; // default: bypass
        for (idx = 0; idx <= NUM_TAPS; idx = idx + 1) begin
            if (sel_clamped == idx[7:0])
                sig_muxed = chain[idx];
        end
    end

    assign sig_out = sig_muxed;

endmodule


//==============================================================================
// Module: muller_c_mesh_node
// Description: 2-input asynchronous Muller C-element with:
//   - Configurable reset (INIT_VAL)
//   - Per-node programmable delay line on the output
//   - Node "excitement" detector for entropy extraction
//==============================================================================
(* DONT_TOUCH = "yes", ALLOW_COMBINATORIAL_LOOPS = "true" *)
module muller_c_mesh_node #(
    parameter PDL_NUM_TAPS = 8
)(
    input  wire       INIT_VAL,
    input  wire       in_horiz,    // Request from the horizontal ring
    input  wire       in_vert,     // Request from the vertical ring
    input  wire       enable,      // Active-high enable / reset
    input  wire [7:0] pdl_sel,     // Programmable delay tap select
    input  wire       noise_en,    // Noise coupling enable
    output wire       q_out,       // Delayed C-element output (fed back into mesh)
    output wire       q_raw,       // Raw C-element output (pre-delay)
    output wire       node_excited // HIGH when node is about to fire (transition pending)
);

    // =========================================================================
    // Core Muller C-element with feedback
    // =========================================================================
    (* KEEP = "TRUE" *) wire q_fb;

    // C-element with enable/init mux:
    //   enable=1: standard C-element majority logic with state feedback
    //   enable=0: force output to INIT_VAL (reset/preload)
    assign q_fb = enable
        ? ((in_horiz & in_vert) | (in_horiz & q_fb) | (in_vert & q_fb))
        : INIT_VAL;

    assign q_raw = q_fb;

    // =========================================================================
    // Programmable Delay Line on C-element output
    // =========================================================================
    // The PDL sits in the feedback path: C-element -> PDL -> q_out -> next nodes.
    // By varying the delay per-node, ring segments acquire incommensurate
    // propagation times, which prevents phase-locking and increases jitter.
    pdl_delay_line #(
        .NUM_TAPS (PDL_NUM_TAPS)
    ) u_pdl (
        .sig_in   (q_fb),
        .sel      (pdl_sel),
        .noise_en (noise_en),
        .sig_out  (q_out)
    );

    // =========================================================================
    // Node Excitement Detector
    // =========================================================================
    // A node is "excited" when BOTH inputs disagree with the current output,
    // meaning the C-element consensus condition is met and it is about to
    // transition. This signal captures the narrow timing window where the
    // outcome depends on sub-gate-delay arrival differences - the highest-
    // entropy moment in the node's operation.
    //
    //   excited = (in_h wants change) AND (in_v wants change)
    //           = (in_h != q_out)     AND (in_v != q_out)
    //
    // We use q_out (post-delay) because that is what the downstream nodes
    // actually see, so it reflects the true state of the ring.
    assign node_excited = (in_horiz ^ q_out) & (in_vert ^ q_out);

endmodule


//==============================================================================
// Module: str_2d_mesh_lattice
// Description: Parameterized NxM Toroidal Mesh of overlapping STRs with:
//   - Per-node enable for dynamic mesh sizing at runtime
//   - Per-node programmable delay lines (PDL)
//   - Per-node PDL enable (bypass or apply delay)
//   - Global noise coupling control
//   - Node excitement output bus for entropy extraction
//   - Configurable INIT_STATE for token/bubble placement
//
// Changes:
//   - `enable` widened from scalar to per-node bus [(ROWS*COLS)-1:0].
//     Each node receives its own enable bit so that inactive nodes can be
//     held in reset (output = INIT_VAL) while the rest of the mesh
//     continues to oscillate.  This supports runtime mesh resizing from
//     str_top via the node_active mask.
//==============================================================================
(* DONT_TOUCH = "yes" *)
module str_2d_mesh_lattice #(
    parameter COLS         = 9,   // Number of columns (horizontal ring length)
    parameter ROWS         = 9,   // Number of rows    (vertical   ring length)
    parameter PDL_NUM_TAPS = 3    // Max delay taps per node
)(
    input  wire [(ROWS*COLS)-1:0]  enable,        // Per-node enable (1=run, 0=hold INIT_VAL)
    input  wire [(ROWS*COLS)-1:0]  INIT_STATE,

    // PDL control
    input  wire [7:0]              pdl_sel,       // Global delay tap select
    input  wire [(ROWS*COLS)-1:0]  pdl_en,        // Per-node PDL enable (1=use pdl_sel, 0=bypass)
    input  wire                    noise_en,      // Global noise coupling enable

    // Outputs
    output wire [(ROWS*COLS)-1:0]  mesh_taps,     // C-element outputs (post-delay)
    output wire [(ROWS*COLS)-1:0]  mesh_taps_raw, // C-element outputs (pre-delay, for diagnostics)
    output wire [(ROWS*COLS)-1:0]  mesh_excited   // Per-node excitement flags (entropy extraction)
);

    // =========================================================================
    // 2D net arrays
    // =========================================================================
    // Post-delay outputs - these form the actual ring feedback paths.
    (* KEEP = "TRUE", DONT_TOUCH = "yes" *) wire [COLS-1:0] M     [0:ROWS-1];
    // Pre-delay (raw) outputs - for observation only, not in the feedback loop.
    (* KEEP = "TRUE" *)                      wire [COLS-1:0] M_raw [0:ROWS-1];
    // Excitement flags.
                                             wire [COLS-1:0] M_exc [0:ROWS-1];

    // =========================================================================
    // Mesh generation
    // =========================================================================
    genvar x, y;
    generate
        for (x = 0; x < COLS; x = x + 1) begin : mesh_col
            for (y = 0; y < ROWS; y = y + 1) begin : mesh_row

                // ---- Flat index for this node ----
                localparam flat = y * COLS + x;

                // ---- Wrap-around indices ----
                localparam prev_x = (x == 0) ? (COLS - 1) : (x - 1);
                localparam prev_y = (y == 0) ? (ROWS - 1) : (y - 1);

                wire in_h;
                wire in_v;

                // -------------------------------------------------------------
                // Horizontal ring input with parity control
                // -------------------------------------------------------------
                // For odd COLS: every link inverts (COLS inversions = odd → oscillates).
                // For even COLS: skip one inversion at the wrap-around (x==0) so
                //   the total inversions per ring = COLS-1 = odd.
                if ((COLS % 2 == 0) && (x == 0)) begin : h_even_bypass
                    assign in_h = M[y][prev_x];
                end else begin : h_invert
                    assign in_h = ~M[y][prev_x];
                end

                // -------------------------------------------------------------
                // Vertical ring input with parity control
                // -------------------------------------------------------------
                if ((ROWS % 2 == 0) && (y == 0)) begin : v_even_bypass
                    assign in_v = M[prev_y][x];
                end else begin : v_invert
                    assign in_v = ~M[prev_y][x];
                end

                // -------------------------------------------------------------
                // Per-node PDL select: use global pdl_sel if pdl_en is set
                // for this node, otherwise bypass (sel=0).
                // -------------------------------------------------------------
                wire [7:0] node_pdl_sel;
                assign node_pdl_sel = pdl_en[flat] ? pdl_sel : 8'd0;

                // -------------------------------------------------------------
                // Init value for this node
                // -------------------------------------------------------------
                wire this_init;
                assign this_init = INIT_STATE[flat];

                // -------------------------------------------------------------
                // Per-node enable
                // -------------------------------------------------------------
                wire this_enable;
                assign this_enable = enable[flat];

                // -------------------------------------------------------------
                // Muller C-element + PDL + excitement detector
                // -------------------------------------------------------------
                muller_c_mesh_node #(
                    .PDL_NUM_TAPS (PDL_NUM_TAPS)
                ) u_node (
                    .INIT_VAL     (this_init),
                    .in_horiz     (in_h),
                    .in_vert      (in_v),
                    .enable       (this_enable),
                    .pdl_sel      (node_pdl_sel),
                    .noise_en     (noise_en),
                    .q_out        (M[y][x]),
                    .q_raw        (M_raw[y][x]),
                    .node_excited (M_exc[y][x])
                );

                // -------------------------------------------------------------
                // Flatten 2D arrays into 1D output buses
                // -------------------------------------------------------------
                assign mesh_taps[flat]     = M[y][x];
                assign mesh_taps_raw[flat] = M_raw[y][x];
                assign mesh_excited[flat]  = M_exc[y][x];

            end
        end
    endgenerate

endmodule