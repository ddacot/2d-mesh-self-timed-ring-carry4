`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/17/2026 06:35:35 PM
// Design Name: 
// Module Name: 90b
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//==============================================================================
// trng_health_monitor.v
//
// Real-time SP 800-90B continuous health test monitor for a binary TRNG source.
//
// Implements:
//   1. Repetition Count Test (RCT)  - detects stuck-at / low-entropy runs
//   2. Adaptive Proportion Test (APT) - detects bias over 1024-bit windows
//   3. Near-hit monitoring over observation intervals
//   4. Coarse entropy quality FSM: GOOD / WARN / BAD
//
// Parameters are configurable for your validated entropy rate H.
// See NIST SP 800-90B §4.3 and §4.4 for threshold derivation.
//==============================================================================

module a90b #(
    // --- RCT parameters ---
    // Max allowed run length before failure.
    // For H=0.5 bits/sample and alpha=2^-20: T ~ 20.
    // Derive from: T = 1 + ceil(-20 / log2(max(p, 1-p)))
    parameter RCT_MAX_RUN       = 20,

    // Near-hit threshold: flag runs >= this length (e.g., 75% of T)
    parameter RCT_NEAR_HIT_THR  = 15,

    // --- APT parameters ---
    // Window size (90B specifies 1024 for binary source)
    parameter APT_WINDOW_SIZE   = 1024,

    // Cutoff count for failure.
    // For H=0.5 and alpha=2^-20, C ~ 598 (derive from binomial tail).
    parameter APT_CUTOFF        = 598,

    // Near-hit threshold (e.g., 75% of cutoff)
    parameter APT_NEAR_HIT_THR  = 449,

    // --- Observation interval ---
    // Number of bits in one observation interval for quality assessment.
    // 1M bits = 20-bit counter
    parameter OBS_INTERVAL_BITS = 20,  // 2^20 = ~1M samples

    // Near-hit count thresholds for state transitions
    parameter NEAR_HIT_WARN_THR = 50,  // -> WARN if near-hits exceed this
    parameter NEAR_HIT_BAD_THR  = 200  // -> BAD  if near-hits exceed this
)(
    input  wire        clk,
    input  wire        rst_n,

    // --- TRNG sample interface ---
    input  wire        sample_valid,   // pulse: new raw bit available
    input  wire        sample_bit,     // the raw entropy bit

    // --- Status outputs ---
    output reg         rct_fail,       // latched RCT failure
    output reg         apt_fail,       // latched APT failure
    output reg  [1:0]  entropy_level,  // 2'b00=BAD, 2'b01=WARN, 2'b10=GOOD
    output reg         interval_done,  // pulse: observation interval complete
    output wire        health_ok       // combinational: no latched failures
);

    // =========================================================================
    // Entropy level encoding
    // =========================================================================
    localparam [1:0] ENT_BAD  = 2'b00;
    localparam [1:0] ENT_WARN = 2'b01;
    localparam [1:0] ENT_GOOD = 2'b10;

    // =========================================================================
    // Internal signals
    // =========================================================================

    // RCT state
    reg                prev_bit;
    reg [15:0]         run_len;
    reg                rct_near_hit_pulse;  // single-cycle pulse on near-hit

    // APT state
    reg [9:0]          apt_win_pos;         // 0 .. APT_WINDOW_SIZE-1
    reg                apt_ref_bit;         // first bit in current window
    reg [10:0]         apt_ref_count;       // count of ref_bit matches
    reg                apt_near_hit_pulse;

    // Observation interval counters
    reg [OBS_INTERVAL_BITS-1:0] obs_count;
    reg [15:0]         rct_fail_count;
    reg [15:0]         rct_near_hit_count;
    reg [15:0]         apt_fail_count;
    reg [15:0]         apt_near_hit_count;

    // Internal fail signals (active for one sample)
    reg                rct_fail_pulse;
    reg                apt_fail_pulse;

    // =========================================================================
    // Health OK: no latched failures
    // =========================================================================
    assign health_ok = ~rct_fail & ~apt_fail;

    // =========================================================================
    // 1. Repetition Count Test (RCT)
    // =========================================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prev_bit           <= 1'b0;
            run_len            <= 16'd1;
            rct_fail           <= 1'b0;
            rct_fail_pulse     <= 1'b0;
            rct_near_hit_pulse <= 1'b0;
        end else begin
            rct_fail_pulse     <= 1'b0;
            rct_near_hit_pulse <= 1'b0;

            if (sample_valid) begin
                if (sample_bit == prev_bit) begin
                    run_len <= run_len + 16'd1;

                    // Failure: run length hit the max
                    if (run_len + 1 >= RCT_MAX_RUN) begin
                        rct_fail       <= 1'b1;   // latched
                        rct_fail_pulse <= 1'b1;
                    end
                    // Near-hit: approaching threshold
                    else if (run_len + 1 >= RCT_NEAR_HIT_THR) begin
                        rct_near_hit_pulse <= 1'b1;
                    end
                end else begin
                    // Transition: reset run counter
                    run_len  <= 16'd1;
                    prev_bit <= sample_bit;
                end
            end
        end
    end

    // =========================================================================
    // 2. Adaptive Proportion Test (APT)
    // =========================================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            apt_win_pos        <= 10'd0;
            apt_ref_bit        <= 1'b0;
            apt_ref_count      <= 11'd0;
            apt_fail           <= 1'b0;
            apt_fail_pulse     <= 1'b0;
            apt_near_hit_pulse <= 1'b0;
        end else begin
            apt_fail_pulse     <= 1'b0;
            apt_near_hit_pulse <= 1'b0;

            if (sample_valid) begin
                if (apt_win_pos == 10'd0) begin
                    // First sample in new window: set reference bit
                    apt_ref_bit   <= sample_bit;
                    apt_ref_count <= 11'd1;
                    apt_win_pos   <= 10'd1;
                end else begin
                    // Accumulate matches
                    if (sample_bit == apt_ref_bit)
                        apt_ref_count <= apt_ref_count + 11'd1;

                    // End of window: evaluate
                    if (apt_win_pos == (APT_WINDOW_SIZE[9:0] - 10'd1)) begin
                        if (apt_ref_count >= APT_CUTOFF) begin
                            apt_fail       <= 1'b1;   // latched
                            apt_fail_pulse <= 1'b1;
                        end
                        else if (apt_ref_count >= APT_NEAR_HIT_THR) begin
                            apt_near_hit_pulse <= 1'b1;
                        end

                        // Reset for next window
                        apt_win_pos   <= 10'd0;
                        apt_ref_count <= 11'd0;
                    end else begin
                        apt_win_pos <= apt_win_pos + 10'd1;
                    end
                end
            end
        end
    end

    // =========================================================================
    // 3. Observation interval counters
    // =========================================================================
    wire obs_interval_end = (obs_count == {OBS_INTERVAL_BITS{1'b1}}) & sample_valid;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            obs_count          <= {OBS_INTERVAL_BITS{1'b0}};
            rct_fail_count     <= 16'd0;
            rct_near_hit_count <= 16'd0;
            apt_fail_count     <= 16'd0;
            apt_near_hit_count <= 16'd0;
            interval_done      <= 1'b0;
        end else begin
            interval_done <= 1'b0;

            if (sample_valid) begin
                // Accumulate hit/near-hit counts
                if (rct_fail_pulse)     rct_fail_count     <= rct_fail_count     + 16'd1;
                if (rct_near_hit_pulse) rct_near_hit_count <= rct_near_hit_count + 16'd1;
                if (apt_fail_pulse)     apt_fail_count     <= apt_fail_count     + 16'd1;
                if (apt_near_hit_pulse) apt_near_hit_count <= apt_near_hit_count + 16'd1;

                if (obs_interval_end) begin
                    interval_done <= 1'b1;
                    // Reset for next interval
                    obs_count          <= {OBS_INTERVAL_BITS{1'b0}};
                    rct_fail_count     <= 16'd0;
                    rct_near_hit_count <= 16'd0;
                    apt_fail_count     <= 16'd0;
                    apt_near_hit_count <= 16'd0;
                end else begin
                    obs_count <= obs_count + 1'b1;
                end
            end
        end
    end

    // =========================================================================
    // 4. Entropy quality FSM
    //
    //    GOOD ──(near_hits > WARN_THR)──► WARN
    //    WARN ──(near_hits > BAD_THR or any fail)──► BAD
    //    WARN ──(clean interval)──► GOOD
    //    BAD  ──(clean interval, no fails)──► WARN  (conservative recovery)
    //    Any  ──(hard fail)──► BAD
    // =========================================================================
    reg [15:0] total_near_hits;

    always @(*) begin
        total_near_hits = rct_near_hit_count + apt_near_hit_count;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            entropy_level <= ENT_GOOD;
        end else if (interval_done) begin
            // Evaluate at end of each observation interval
            if (rct_fail_count > 0 || apt_fail_count > 0) begin
                // Any hard failure -> BAD
                entropy_level <= ENT_BAD;
            end else begin
                case (entropy_level)
                    ENT_GOOD: begin
                        if (total_near_hits >= NEAR_HIT_BAD_THR)
                            entropy_level <= ENT_BAD;
                        else if (total_near_hits >= NEAR_HIT_WARN_THR)
                            entropy_level <= ENT_WARN;
                        // else stay GOOD
                    end
                    ENT_WARN: begin
                        if (total_near_hits >= NEAR_HIT_BAD_THR)
                            entropy_level <= ENT_BAD;
                        else if (total_near_hits < NEAR_HIT_WARN_THR)
                            entropy_level <= ENT_GOOD;  // recovered
                        // else stay WARN
                    end
                    ENT_BAD: begin
                        // Conservative: only recover to WARN after a clean interval
                        if (total_near_hits < NEAR_HIT_WARN_THR)
                            entropy_level <= ENT_WARN;
                        // else stay BAD
                    end
                    default: entropy_level <= ENT_BAD;
                endcase
            end
        end
    end

endmodule
