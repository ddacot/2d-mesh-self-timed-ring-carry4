`timescale 1ns / 1ps
//==============================================================================
// STR stage using latch-based C-element
//  Inputs:
//    f   - forward input
//    r   - reverse input
//    set - async set
//    clr - async clear
//  Output:
//    c   - stage output (C-element state)
//==============================================================================

module str_stage_latch_celem (
    input  wire f,
    input  wire r,
    input  wire set,
    input  wire clr,
    output wire c
);

    // Internal latch nodes (cross-coupled)
    wire q;
    wire qb;

    //-------------------------------------------------------------------------
    // C-element-like control: decide when we want to move toward 1 or 0
    // You should adapt agree_1 / agree_0 to match your exact equation.
    // Example placeholder:
    //   - When f=1 and r=0  → tend to set
    //   - When f=0 and r=1  → tend to clear
    //   - Other combos → hold
    //-------------------------------------------------------------------------

    wire agree_1 = (~f & ~r);
    wire agree_0 = (f & ~r);

    // Async overrides
    wire force_set = set;
    wire force_clr = clr;

    // Effective set/reset requests
    wire req_set = (agree_1 & ~force_clr) | force_set;
    wire req_clr = (agree_0 & ~force_set) | force_clr;

    //-------------------------------------------------------------------------
    // Cross-coupled LDCE latches
    //
    // Idea:
    //   - q tends to 1 when req_set is asserted and not cleared
    //   - qb tends to 1 when req_clr is asserted and not set
    //   - Otherwise, they hold (G low), so q/qb keep previous state
    //
    // We use G as an async enable (self-timed), not a global clock, which
    // increases sensitivity to local timing noise and metastability.
    //-------------------------------------------------------------------------

    wire g_q  = req_set | req_clr;  // enable window for q
    wire g_qb = req_set | req_clr;  // same window for qb (can be differentiated if desired)

    wire d_q  = req_set ? 1'b1 :
                req_clr ? 1'b0 :
                          q;        // hold

    wire d_qb = req_clr ? 1'b1 :
                req_set ? 1'b0 :
                          qb;       // hold

    // Latch q
    (* keep = "true", dont_touch = "true" *)
    LDCE #(
        .INIT(1'b0)
    ) u_ldce_q (
        .Q  (q),          // Data output
        .CLR(clr),        // Asynchronous clear (global clear dominates)
        .D  (d_q),        // Data input
        .G  (g_q),        // Gate input (self-timed enable)
        .GE (1'b1)        // Gate enable always on
    );

    // Latch qb (complementary node)
    (* keep = "true", dont_touch = "true" *)
    LDCE #(
        .INIT(1'b1)
    ) u_ldce_qb (
        .Q  (qb),
        .CLR(set),        // Optional: async clear tied to set (can also use clr)
        .D  (d_qb),
        .G  (g_qb),
        .GE (1'b1)
    );

    // Export q as the STR stage output
    gated_clock_ff ff(
    .clk(q),        // main clock
    .clk_en(c),     // clock enable (Clock Enable in the image)
    .data_in(q),    // external data input to the comb gate
    .q_out(c)       // registered output
    );

    //assign c = q;

endmodule

