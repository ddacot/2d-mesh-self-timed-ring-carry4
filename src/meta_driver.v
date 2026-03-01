`timescale 1ns / 1ps
//==============================================================================
// meta_driver.v  (str_entropy_servo)
//
// Combined phase + entropy-quality servo for STR-based TRNG.
//
// Entropy extraction path (scaled carrystr_str architecture):
//
//   ALL STR CARRY4 O outputs ──► STR_LEN_MAX/2 ddcx pairs
//        (str_carry_o)                │
//                              ┌──────▼───────┐
//                              │ ddcx cells   │  (adjacent carry_o pairs)
//                              │ in1=co[2k+1] │
//                              │ in2=co[2k]   │
//                              └──────┬───────┘
//                                     │ data_tmp[STR_LEN_MAX-1:0]
//                              ┌──────▼───────┐
//                              │ STR_LEN_MAX/8│
//                              │ XOR CARRY4s  │  (mixing)
//                              └──────┬───────┘
//                                     │ data_t[STR_LEN_MAX-1:0]
//                              ┌──────▼───────┐
//                              │ ^data_t      │  = meta_raw
//                              └──────┬───────┘
//                                     │
//                           sync FF → entropy_bit
//
// Constraints: STR_LEN_MAX must be a multiple of 8.
//==============================================================================

(* DONT_TOUCH = "yes" *)
module meta_driver #(
    parameter STR_LEN_MAX    = 32,

    // --- Phase accumulator ---
    parameter ACCUM_W        = 10,
    parameter BIAS_THR       = 64,

    // --- Servo bounds ---
    parameter MIN_LENGTH     = 3,
    parameter INIT_TOKENS    = 1,
    parameter INIT_LENGTH    = 5,

    // --- Timing ---
    parameter SETTLE_W       = 4,

    // --- Oscillation constraint ---
    parameter ENSURE_BUBBLE  = 1,

    // --- 90B health test parameters ---
    parameter RCT_MAX_RUN       = 20,
    parameter RCT_NEAR_HIT_THR  = 15,
    parameter APT_WINDOW_SIZE   = 1024,
    parameter APT_CUTOFF        = 598,
    parameter APT_NEAR_HIT_THR  = 449,
    parameter OBS_INTERVAL_BITS = 16,
    parameter NEAR_HIT_WARN_THR = 50,
    parameter NEAR_HIT_BAD_THR  = 200,

    // --- Health-aware servo tuning ---
    parameter DITHER_STEP    = 1,
    parameter EMERGENCY_STEP = 3
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        enable,

    // --- STR tap inputs (raw Muller outputs, for edge detection) ---
    input  wire        tap_a,
    input  wire        tap_b,
    
    input  wire [4:0] TAP_A_IDX,
    input  wire [4:0] TAP_B_IDX,

    // --- STR CARRY4 O outputs (for entropy extraction) ---
    input  wire [STR_LEN_MAX-1:0] str_carry_o,

    // --- Software-configurable phase target ---
    input  wire signed [ACCUM_W:0] sw_phase_target,

    // --- Entropy output ---
    output wire        entropy_bit,
    output wire        entropy_valid,

    // --- STR control outputs ---
    output reg  [7:0]  ring_length,
    output reg  [7:0]  token_count,
    output reg  [STR_LEN_MAX-1:0] str_init_pattern,
    output reg         str_enable,

    // --- Health status outputs ---
    output wire        health_ok,
    output wire [1:0]  entropy_level,
    output wire        rct_fail,
    output wire        apt_fail,

    // --- Debug ---
    output wire        phase_lead,
    output wire [2:0]  servo_state_o,
    output wire        dither_active,
    output wire signed [ACCUM_W:0] dbg_phase_acc
);

    // =====================================================================
    // Constants
    // =====================================================================
    localparam [7:0] LEN_MAX_8 = STR_LEN_MAX[7:0];
    localparam [7:0] LEN_MIN_8 = MIN_LENGTH[7:0];

    localparam NUM_DDCX       = STR_LEN_MAX / 2;   // one ddcx per adjacent pair
    localparam NUM_XOR_CARRY4 = STR_LEN_MAX / 8;   // one CARRY4 per 8 bits

    localparam signed [ACCUM_W:0] ACC_PLUS_1  =  1;
    localparam signed [ACCUM_W:0] ACC_MINUS_1 = -1;
    localparam signed [ACCUM_W:0] ACC_ZERO    =  0;
    localparam signed [ACCUM_W:0] POS_THR     =  BIAS_THR;
    localparam signed [ACCUM_W:0] NEG_THR     = -BIAS_THR;

    localparam [1:0] ENT_BAD  = 2'b00;
    localparam [1:0] ENT_WARN = 2'b01;
    localparam [1:0] ENT_GOOD = 2'b10;

    // =====================================================================
    // 1. Entropy extraction - full-width, scaled to STR_LEN_MAX
    //
    // 1a. STR_LEN_MAX/2 ddcx dithering cells
    //     Each ddcx pairs adjacent carry_o outputs (cross-connected):
    //       ddcx[k]: in1 = str_carry_o[2k+1], in2 = str_carry_o[2k]
    //                otpt = data_tmp[2k+1 : 2k]
    //     Total: STR_LEN_MAX bits of data_tmp
    //
    // 1b. STR_LEN_MAX/8 XOR CARRY4 mixing stages
    //     Each CARRY4 takes 8 bits of data_tmp (interleaved even/odd)
    //     and produces 8 bits of data_t via XOR + carry propagation.
    //
    // 1c. XOR reduction
    //     meta_raw = ^data_t   (STR_LEN_MAX-wide XOR)
    // =====================================================================

    // --- 1a. ddcx dithering cells ---
    (* KEEP = "TRUE" *) (* DONT_TOUCH = "yes" *)
    wire [STR_LEN_MAX-1:0] data_tmp;
    (* KEEP = "TRUE" *) (* DONT_TOUCH = "yes" *)
    wire [STR_LEN_MAX-1:0] data_tmp1;
    
    genvar gi;
    generate
        for (gi = 0; gi < STR_LEN_MAX; gi = gi + 2) begin : gen_ddcx
            (* KEEP = "TRUE" *) (* DONT_TOUCH = "yes" *) (* ALLOW_COMBINATORIAL_LOOPS = "true" *)
            ddcx ddcx_inst(
                .in1    (str_carry_o[TAP_A_IDX] + data_t[gi]),   // cross: higher index as in1
                .in2    (str_carry_o[TAP_B_IDX] + data_t[gi]),      //        lower  index as in2
                .otpt   (data_tmp[gi+1:gi])
            );
        end
    endgenerate

    // --- 1b. XOR CARRY4 mixing ---
    //
    // Each CARRY4 handles 8 consecutive data_tmp bits:
    //   S  = { data_tmp[base+0], data_tmp[base+2], data_tmp[base+4], data_tmp[base+6] }
    //   DI = { data_tmp[base+1], data_tmp[base+3], data_tmp[base+5], data_tmp[base+7] }
    //   CO → { data_t[base+0],   data_t[base+2],   data_t[base+4],   data_t[base+6]  }
    //   O  → { data_t[base+1],   data_t[base+3],   data_t[base+5],   data_t[base+7]  }
    //
    // With S[j]=data_tmp_even and DI[j]=data_tmp_odd:
    //   O[j]  = carry_in[j] XOR S[j]   (XOR mixing with propagated carry)
    //   CO[j] = S[j] ? carry_in[j] : DI[j]  (carry-mux selects path)
    // =====================================================================
    (* KEEP = "TRUE" *) (* DONT_TOUCH = "yes" *)
    wire [STR_LEN_MAX-1:0] data_t;

    generate
        for (gi = 0; gi < STR_LEN_MAX; gi = gi + 8) begin : gen_xor_mix
            (* KEEP = "TRUE" *) (* DONT_TOUCH = "yes" *) (* ALLOW_COMBINATORIAL_LOOPS = "true" *)
            CARRY4 xor_mix (
                .CO     ({data_t[gi+0], data_t[gi+2], data_t[gi+4], data_t[gi+6]}),
                .O      ({data_t[gi+1], data_t[gi+3], data_t[gi+5], data_t[gi+7]}),
                .CI     (0),
                .CYINIT (0),
                .DI     ({data_tmp[gi+1], data_tmp[gi+3], data_tmp[gi+5], data_tmp[gi+7]}),
                .S      ({data_tmp[gi+0], data_tmp[gi+2], data_tmp[gi+4], data_tmp[gi+6]})
            );
        end
    endgenerate

    // --- 1c. XOR reduction → raw entropy bit ---
    (* DONT_TOUCH = "yes" *)
    // 1) Sample async bus into clock domain (two-stage quantizer)
    (* ASYNC_REG = "TRUE" *) reg [STR_LEN_MAX-1:0] q1;
    (* ASYNC_REG = "TRUE" *) reg [STR_LEN_MAX-1:0] q2;
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q1 <= {STR_LEN_MAX{1'b0}};
            q2 <= {STR_LEN_MAX{1'b0}};
        end else begin
            q1 <= data_t;   // capture spatial snapshot of STR/mesh
            q2 <= q1;       // metastability resolution
        end
    end
    
    // 2) XOR reduction in clock domain
    assign entropy_bit = ^q2;
        
    // =====================================================================
    // 3. tap_a edge detector (clk domain)
    // =====================================================================
    (* ASYNC_REG = "TRUE" *) reg sync_tapa_0;
    (* ASYNC_REG = "TRUE" *) reg sync_tapa_1;
    reg sync_tapa_2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_tapa_0 <= 1'b0;
            sync_tapa_1 <= 1'b0;
            sync_tapa_2 <= 1'b0;
        end else begin
            sync_tapa_0 <= tap_a;
            sync_tapa_1 <= sync_tapa_0;
            sync_tapa_2 <= sync_tapa_1;
        end
    end

    wire sample_edge = sync_tapa_1 & ~sync_tapa_2;

    // =====================================================================
    // 4. 90B Health monitor
    // =====================================================================
    wire        hm_rct_fail;
    wire        hm_apt_fail;
    wire [1:0]  hm_entropy_level;
    wire        hm_interval_done;
    wire        hm_health_ok;

    a90b #(
        .RCT_MAX_RUN       (RCT_MAX_RUN),
        .RCT_NEAR_HIT_THR  (RCT_NEAR_HIT_THR),
        .APT_WINDOW_SIZE   (APT_WINDOW_SIZE),
        .APT_CUTOFF        (APT_CUTOFF),
        .APT_NEAR_HIT_THR  (APT_NEAR_HIT_THR),
        .OBS_INTERVAL_BITS  (OBS_INTERVAL_BITS),
        .NEAR_HIT_WARN_THR  (NEAR_HIT_WARN_THR),
        .NEAR_HIT_BAD_THR   (NEAR_HIT_BAD_THR)
    ) u_health (
        .clk           (clk),
        .rst_n         (rst_n),
        .sample_valid  (sample_edge),
        .sample_bit    (meta_resolved),
        .rct_fail      (hm_rct_fail),
        .apt_fail      (hm_apt_fail),
        .entropy_level (hm_entropy_level),
        .interval_done (hm_interval_done),
        .health_ok     (hm_health_ok)
    );

    assign health_ok      = hm_health_ok;
    assign entropy_level  = hm_entropy_level;
    assign rct_fail       = hm_rct_fail;
    assign apt_fail       = hm_apt_fail;

    // =====================================================================
    // 5. Extended FSM states
    // =====================================================================
    localparam [2:0] S_RUN       = 3'b000;
    localparam [2:0] S_EVAL      = 3'b001;
    localparam [2:0] S_HEALTH    = 3'b010;
    localparam [2:0] S_DECIDE    = 3'b011;
    localparam [2:0] S_RECONF    = 3'b100;
    localparam [2:0] S_SETTLE    = 3'b101;
    localparam [2:0] S_DITHER    = 3'b110;

    reg [2:0]               state;
    reg [ACCUM_W-1:0]       sample_cnt;
    reg signed [ACCUM_W:0]  phase_acc;
    reg [SETTLE_W-1:0]      settle_cnt;

    reg [1:0]               latched_health;
    reg                     health_interval_seen;

    reg                     dither_dir;
    reg                     in_dither;
    reg [1:0]               dither_attempts;

    reg [1:0]               prev_health;

    assign servo_state_o = state;
    assign dither_active = in_dither;

    assign entropy_valid = (state == S_RUN) & enable & hm_health_ok;

    // =====================================================================
    // 6. Phase threshold detection (relative to software target)
    // =====================================================================
    wire signed [ACCUM_W+1:0] phase_acc_ext;
    wire signed [ACCUM_W+1:0] phase_tgt_ext;
    wire signed [ACCUM_W+1:0] phase_error;

    assign phase_acc_ext = {{1{phase_acc[ACCUM_W]}}, phase_acc};
    assign phase_tgt_ext = {{1{sw_phase_target[ACCUM_W]}}, sw_phase_target};
    assign phase_error   = phase_acc_ext - phase_tgt_ext;

    localparam signed [ACCUM_W+1:0] POS_ERR_THR =  BIAS_THR;
    localparam signed [ACCUM_W+1:0] NEG_ERR_THR = -BIAS_THR;

    wire biased_pos  = (phase_error >= POS_ERR_THR);
    wire biased_neg  = (phase_error <= NEG_ERR_THR);
    wire phase_ok    = ~biased_pos & ~biased_neg;
    wire window_full = (sample_cnt == {ACCUM_W{1'b1}});

    assign dbg_phase_acc = phase_acc;

    // =====================================================================
    // 7. Token / length step computation
    // =====================================================================
    wire [7:0] tok_max = ENSURE_BUBBLE[0] ? (ring_length - 8'd1) : ring_length;

    wire       inc1_grow   = (token_count >= tok_max);
    wire [7:0] inc1_tokens = inc1_grow ? 8'd1 : (token_count + 8'd1);
    wire [7:0] inc1_length = inc1_grow ? (ring_length + 8'd1) : ring_length;
    wire       can_inc1    = inc1_grow ? (ring_length < LEN_MAX_8) : 1'b1;

    wire       dec1_shrink = (token_count <= 8'd1);
    wire [7:0] dec1_tok    = dec1_shrink
                             ? (ENSURE_BUBBLE[0] ? (ring_length - 8'd2) : (ring_length - 8'd1))
                             : (token_count - 8'd1);
    wire [7:0] dec1_len    = dec1_shrink ? (ring_length - 8'd1) : ring_length;
    wire       can_dec1    = dec1_shrink ? (ring_length > LEN_MIN_8) : 1'b1;

    wire [7:0] tok_plus_2  = token_count + 8'd2;
    wire [7:0] tok_minus_2 = token_count - 8'd2;

    wire [7:0] inc2_tokens = (tok_plus_2 > tok_max) ? tok_max : tok_plus_2;
    wire [7:0] inc2_length = (tok_plus_2 > tok_max && ring_length < LEN_MAX_8)
                             ? (ring_length + 8'd1) : ring_length;
    wire       can_inc2    = (token_count < tok_max) || (ring_length < LEN_MAX_8);

    wire [7:0] dec2_tokens = (token_count <= 8'd2) ? 8'd1 : (token_count - 8'd2);
    wire [7:0] dec2_length = (token_count <= 8'd2 && ring_length > LEN_MIN_8)
                             ? (ring_length - 8'd1) : ring_length;
    wire       can_dec2    = (token_count > 8'd1) || (ring_length > LEN_MIN_8);

    wire [7:0] emg_tok_inc = (token_count + EMERGENCY_STEP[7:0] > tok_max)
                             ? 8'd1 : (token_count + EMERGENCY_STEP[7:0]);
    wire [7:0] emg_len_inc = (token_count + EMERGENCY_STEP[7:0] > tok_max)
                             ? ((ring_length < LEN_MAX_8) ? ring_length + 8'd1 : ring_length)
                             : ring_length;

    wire [7:0] emg_tok_dec = (token_count <= EMERGENCY_STEP[7:0])
                             ? 8'd1 : (token_count - EMERGENCY_STEP[7:0]);
    wire [7:0] emg_len_dec = (token_count <= EMERGENCY_STEP[7:0] && ring_length > LEN_MIN_8)
                             ? (ring_length - 8'd1) : ring_length;

    // =====================================================================
    // 8. Init pattern generator
    // =====================================================================
    reg [STR_LEN_MAX-1:0] next_init;
    integer j;

    always @(*) begin
        next_init = {STR_LEN_MAX{1'b0}};
        for (j = 0; j < STR_LEN_MAX; j = j + 1) begin
            if (j[7:0] < token_count)
                next_init[j] = 1'b1;
        end
    end

    // =====================================================================
    // 9. Main FSM: health-aware servo
    // =====================================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state               <= S_RECONF;
            sample_cnt          <= {ACCUM_W{1'b0}};
            phase_acc           <= ACC_ZERO;
            settle_cnt          <= {SETTLE_W{1'b1}};
            ring_length         <= INIT_LENGTH[7:0];
            token_count         <= INIT_TOKENS[7:0];
            str_init_pattern    <= {STR_LEN_MAX{1'b0}};
            str_enable          <= 1'b0;
            latched_health      <= ENT_GOOD;
            health_interval_seen<= 1'b0;
            dither_dir          <= 1'b0;
            in_dither           <= 1'b0;
            dither_attempts     <= 2'd0;
            prev_health         <= ENT_GOOD;

        end else if (!enable) begin
            str_enable          <= 1'b0;
            state               <= S_RECONF;
            sample_cnt          <= {ACCUM_W{1'b0}};
            phase_acc           <= ACC_ZERO;
            in_dither           <= 1'b0;
            health_interval_seen<= 1'b0;

        end else begin

            if (hm_interval_done)
                health_interval_seen <= 1'b1;

            case (state)

                S_RUN: begin
                    if (sample_edge) begin
                        if (meta_resolved)
                            phase_acc <= phase_acc + ACC_PLUS_1;
                        else
                            phase_acc <= phase_acc + ACC_MINUS_1;

                        if (window_full)
                            state <= S_EVAL;
                        else
                            sample_cnt <= sample_cnt +
                                          {{(ACCUM_W-1){1'b0}}, 1'b1};
                    end
                end

                S_EVAL: begin
                    latched_health <= hm_entropy_level;

                    if (health_interval_seen)
                        state <= S_DECIDE;
                    else
                        state <= S_HEALTH;
                end

                S_HEALTH: begin
                    if (hm_interval_done) begin
                        latched_health       <= hm_entropy_level;
                        health_interval_seen <= 1'b1;
                        state                <= S_DECIDE;
                    end
                end

                S_DECIDE: begin
                    sample_cnt <= {ACCUM_W{1'b0}};
                    phase_acc  <= ACC_ZERO;

                    case (latched_health)

                        ENT_GOOD: begin
                            in_dither       <= 1'b0;
                            dither_attempts <= 2'd0;

                            if (biased_pos && can_dec1) begin
                                token_count <= dec1_tok;
                                ring_length <= dec1_len;
                                str_enable  <= 1'b0;
                                state       <= S_RECONF;
                            end else if (biased_neg && can_inc1) begin
                                token_count <= inc1_tokens;
                                ring_length <= inc1_length;
                                str_enable  <= 1'b0;
                                state       <= S_RECONF;
                            end else begin
                                state <= S_RUN;
                            end
                        end

                        ENT_WARN: begin
                            if (biased_pos && can_dec2) begin
                                token_count <= dec2_tokens;
                                ring_length <= dec2_length;
                                str_enable  <= 1'b0;
                                in_dither   <= 1'b0;
                                state       <= S_RECONF;
                            end else if (biased_neg && can_inc2) begin
                                token_count <= inc2_tokens;
                                ring_length <= inc2_length;
                                str_enable  <= 1'b0;
                                in_dither   <= 1'b0;
                                state       <= S_RECONF;
                            end else begin
                                state <= S_DITHER;
                            end
                        end

                        ENT_BAD: begin
                            in_dither <= 1'b0;

                            if (!dither_dir) begin
                                token_count <= emg_tok_inc;
                                ring_length <= emg_len_inc;
                            end else begin
                                token_count <= emg_tok_dec;
                                ring_length <= emg_len_dec;
                            end
                            dither_dir <= ~dither_dir;

                            str_enable <= 1'b0;
                            state      <= S_RECONF;
                        end

                        default: begin
                            state <= S_RECONF;
                        end
                    endcase

                    prev_health <= latched_health;
                end

                S_DITHER: begin
                    in_dither <= 1'b1;

                    if (dither_attempts >= 2'd3) begin
                        dither_attempts <= 2'd0;
                        dither_dir      <= ~dither_dir;

                        if (!dither_dir && can_inc2) begin
                            token_count <= inc2_tokens;
                            ring_length <= inc2_length;
                        end else if (can_dec2) begin
                            token_count <= dec2_tokens;
                            ring_length <= dec2_length;
                        end
                    end else begin
                        if (!dither_dir && can_inc1) begin
                            token_count <= inc1_tokens;
                            ring_length <= inc1_length;
                        end else if (dither_dir && can_dec1) begin
                            token_count <= dec1_tok;
                            ring_length <= dec1_len;
                        end

                        dither_dir      <= ~dither_dir;
                        dither_attempts <= dither_attempts + 2'd1;
                    end

                    str_enable <= 1'b0;
                    state      <= S_RECONF;
                end

                S_RECONF: begin
                    str_enable           <= 1'b0;
                    str_init_pattern     <= next_init;
                    settle_cnt           <= {SETTLE_W{1'b1}};
                    health_interval_seen <= 1'b0;
                    state                <= S_SETTLE;
                end

                S_SETTLE: begin
                    str_enable <= 1'b1;

                    if (settle_cnt == {SETTLE_W{1'b0}}) begin
                        state      <= S_RUN;
                        sample_cnt <= {ACCUM_W{1'b0}};
                        phase_acc  <= ACC_ZERO;
                    end else begin
                        settle_cnt <= settle_cnt -
                                      {{(SETTLE_W-1){1'b0}}, 1'b1};
                    end
                end

                default: state <= S_RECONF;

            endcase
        end
    end

endmodule