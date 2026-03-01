// 2-input Muller C-element with 64-tap Synthesizable PDL for Artix-7
module muller_gate (
    input  wire f,           // Forward handshake input
    input  wire r,           // Reverse handshake input
    input  wire clr,         // Async clear
    input  wire set,         // Async set
    input  wire [7:0] sel,   // Selects delay tap (0=min/bypass, 63=max)
    input  wire noise_en,    // Enable local toggling load
    output wire c            // STR stage output
);
    wire f_delayed;
    wire q, qn;

    // =========================================================================
    // 1. Synthesizable PDL using chained CARRY4 primitives [cite: 94, 99, 131]
    //    16 CARRY4 instances = 64 taps.
    //    Each tap adds tens of picoseconds of routing delay.
    // =========================================================================
    wire [63:0] taps;        // All 64 carry-chain taps
    wire [15:0] co_bus [3:0]; // Intermediate wiring (unused, for clarity)

    // --- Stage 0: First CARRY4 uses CYINIT to inject signal 'f' ---
    wire [3:0] co0;
    CARRY4 pdl_inst0 (
        .CO(co0),
        .O(),
        .CI(1'b0),
        .CYINIT(f),        // Seed the chain with 'f'
        .DI(4'b0000),
        .S(4'b1111)
    );
    assign taps[3:0] = co0;

    // --- Stages 1-15: Each CARRY4 chains from the previous CO[3] ---
    wire [3:0] co1;
    CARRY4 pdl_inst1 (
        .CO(co1), .O(), .CI(co0[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[7:4] = co1;

    wire [3:0] co2;
    CARRY4 pdl_inst2 (
        .CO(co2), .O(), .CI(co1[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[11:8] = co2;

    wire [3:0] co3;
    CARRY4 pdl_inst3 (
        .CO(co3), .O(), .CI(co2[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[15:12] = co3;

    wire [3:0] co4;
    CARRY4 pdl_inst4 (
        .CO(co4), .O(), .CI(co3[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[19:16] = co4;

    wire [3:0] co5;
    CARRY4 pdl_inst5 (
        .CO(co5), .O(), .CI(co4[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[23:20] = co5;

    wire [3:0] co6;
    CARRY4 pdl_inst6 (
        .CO(co6), .O(), .CI(co5[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[27:24] = co6;

    wire [3:0] co7;
    CARRY4 pdl_inst7 (
        .CO(co7), .O(), .CI(co6[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[31:28] = co7;

    wire [3:0] co8;
    CARRY4 pdl_inst8 (
        .CO(co8), .O(), .CI(co7[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[35:32] = co8;

    wire [3:0] co9;
    CARRY4 pdl_inst9 (
        .CO(co9), .O(), .CI(co8[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[39:36] = co9;

    wire [3:0] co10;
    CARRY4 pdl_inst10 (
        .CO(co10), .O(), .CI(co9[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[43:40] = co10;

    wire [3:0] co11;
    CARRY4 pdl_inst11 (
        .CO(co11), .O(), .CI(co10[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[47:44] = co11;

    wire [3:0] co12;
    CARRY4 pdl_inst12 (
        .CO(co12), .O(), .CI(co11[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[51:48] = co12;

    wire [3:0] co13;
    CARRY4 pdl_inst13 (
        .CO(co13), .O(), .CI(co12[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[55:52] = co13;

    wire [3:0] co14;
    CARRY4 pdl_inst14 (
        .CO(co14), .O(), .CI(co13[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[59:56] = co14;

    wire [3:0] co15;
    CARRY4 pdl_inst15 (
        .CO(co15), .O(), .CI(co14[3]), .CYINIT(1'b0),
        .DI(4'b0000), .S(4'b1111)
    );
    assign taps[63:60] = co15;

    // =========================================================================
    // Tap selection MUX [cite: 94, 134]
    //   sel = 6'b000000 → bypass (raw f, no delay)
    //   sel = 6'b000001 → taps[0]  (1 carry element)
    //   sel = 6'b111111 → taps[62] (max delay, 63rd carry element)
    // =========================================================================
    assign f_delayed = (sel == 6'd0) ? f : taps[sel - 1];

    // =========================================================================
    // 2. Muller C-element Core Logic [cite: 306, 332]
    //    Cn = ~CLR * (~R*F + F*Cn-1 + ~R*Cn-1) + SET
    // =========================================================================
    wire set_core = (~r & f_delayed) | (f_delayed & q) | (~r & q);
    wire rst_core = (r & ~f_delayed) | (~f_delayed & ~q) | (r & ~q);
    wire do_set = set | (~clr & set_core);
    wire do_rst = clr | (~set & rst_core);

    // =========================================================================
    // 3. Metastable State Element (LDCE Pair) [cite: 176, 205, 349]
    //    G tied to 1 for constant transparency [cite: 233, 412].
    // =========================================================================
    (* BEL = "D6LATCH", LOC = "SLICE_X0Y0" *)
    LDCE #(.INIT(1'b0)) LDCE_Q (
        .Q(q),
        .D(do_set),
        .G(1'b1),
        .GE(1'b1),
        .CLR(do_rst)
    );
    (* BEL = "C5LATCH", LOC = "SLICE_X0Y0" *)
    LDCE #(.INIT(1'b1)) LDCE_QN (
        .Q(qn),
        .D(do_rst),
        .G(1'b1),
        .GE(1'b1),
        .CLR(do_set)
    );

    // =========================================================================
    // 4. Configurable Noisy Load [cite: 103, 167, 169]
    // =========================================================================
    (* DONT_TOUCH = "yes" *)
    wire noise_node;
    LUT2 #(.INIT(4'h6)) noise_gen (.O(noise_node), .I0(q), .I1(noise_en));

    assign c = q;

endmodule