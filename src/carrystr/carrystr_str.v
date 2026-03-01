`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/30/2024 05:24:04 PM
// Design Name: 
// Module Name: carrystr_str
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

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
module carrystr_str #(
    parameter  LEN	     = 4,
    parameter  STR_INIT	 = 4'b0000
)(
    rstn,
    clr,
    set,
    clk,
    data,
    n,
    str_clk,
    str_clk_in,
    cin,
    cyinit,
    data_in,
    cout,
    en
);

//------------------------------------------------------------------------------
// Ports declaration
//------------------------------------------------------------------------------
input            rstn;  // Active low reset
input  [LEN-1:0] clr;
input  [LEN-1:0] set;
input clk;
input en;
output [7:0] data;
output [3:0] str_clk;
input [3:0] str_clk_in;

input cin;
input [1:0] n;
input cyinit;
output cout;
input [7:0] data_in;
//------------------------------------------------------------------------------
// Local signal declarations
//------------------------------------------------------------------------------
wire CI;
wire [1:0] n;
wire CYINIT;
wire [3:0] CO;
wire [3:0] DI;
wire [3:0] R;
wire [3:0] S;
wire [3:0] O;
wire [3:0] O_O;
wire [3:0] O_O_O;

wire [3:0] out1;
wire [3:0] out2;
wire [7:0] data_in;

wire [LEN-1:0] f;
wire [LEN-1:0] r;
wire [LEN-1:0] c_tmp;
wire [LEN-1:0] c;
wire [LEN-1:0] c2;
wire out;
//wire out1;
wire out3;
wire out4;
wire out5;
wire out6;
wire [7:0] data;
wire [7:0] data_t;
wire [7:0] data_tmp;
reg [7:0] data_tmp_reg;

wire [7:0] data_mix;

(* clock_buffer_type = "BUFG" *) wire [3:0] OO;
(* clock_buffer_type = "BUFG" *) wire [3:0] OOO;

wire [3:0] str_clk;
wire [3:0] str_clk_in;
assign str_clk = O;
//------------------------------------------------------------------------------
//
// STR main logic
//
//------------------------------------------------------------------------------
assign data = data_t;

//(* clock_buffer_type = "BUFG" *) wire [3:0] clk_buf_O;
//(* clock_buffer_type = "BUFG" *) wire [3:0] clk_buf_OOO;

genvar i;

wire [31:0] phase_o1;
wire [1:0] err_o1;
wire locked_o1;

wire [31:0] phase_o2;
wire [1:0] err_o2;
wire locked_o2;
dpll #(.INITIAL_PHASE_STEP(32'h10000000)) dpll
(
	//
	.i_clk     (clk),
	//
	.i_ld      (~rstn),
	.i_step    (1),
	//
	.i_ce      (rstn),
	.i_input   (locked_o2),
	.i_lgcoeff (32'h1),
	.o_phase   (phase_o1),
	.o_err     (err_o1),
	.o_locked  (locked_o1)
);

dpll #(.INITIAL_PHASE_STEP(32'h10000000)) dpll1
(
	//
	.i_clk     (clk),
	//
	.i_ld      (~rstn),
	.i_step    (1),
	//
	.i_ce      (rstn),
	.i_input   (locked_o1),
	.i_lgcoeff (32'h1),
	.o_phase   (phase_o2),
	.o_err     (err_o2),
	.o_locked  (locked_o2)
);


(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
assign OO[0]  = phase_o1[31];
assign OOO[0] = phase_o2[31];

assign OO[1]  = O[1];
assign OOO[1] = O[4];

assign OO[2]  = O[3];
assign OOO[2] = O[2];

assign OO[3]  = O[0];
assign OOO[3] = O[3];


//generate
//    for (i = 1; i < 3; i=i+1) 
//    begin
////    (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
////    LUT1 LUT(.I(del[i-1]) , .O(i));
//    LDCE #(
//        .INIT(1'b0) // Initial value of latch (1'b0 or 1'b1)
//    ) LDCE_inst (
//       .Q(del[i]),      // Data output
//       .CLR(0),  // Asynchronous clear/reset input
//       .D(del[i-1]),      // Data input
//       .G(1),      // Gate input
//       .GE(1)     // Gate enable input
//    );
//    end
//endgenerate

generate
    for (i = 0; i < 1; i=i+1) 
    begin
        (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATORIAL_LOOPS = "true" *)
        CARRY4 XOR (
           .CO      ({data_t[i],   data_t[i+2], data_t[i+4], data_t[i+6]}),                     // 4-bit carry out
           .O       ({data_t[i+1], data_t[i+3], data_t[i+5], data_t[i+7]}),                     // 4-bit carry chain XOR data out
           .CI      (0), // 1-bit carry cascade input
           .CYINIT  (0), // 1-bit carry initialization
           .DI      ({data_tmp[i+1], data_tmp[i+3], data_tmp[i+5], data_tmp[i+7]}),             // 4-bit carry-MUX data in
           .S       ({data_tmp[i],   data_tmp[i+2], data_tmp[i+4], data_tmp[i+6]})              // 4-bit carry-MUX select input
        );
    end
endgenerate

generate
    for (i=0; i < 8; i=i+2) 
    begin
        (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
        ddcx ddcx1(
            .in1    ( OO[O[1]]),
            .in2    (OOO[O[1]]),
            .clk    (clk),
            .rstn   (rstn),
            .otpt   (data_tmp[i+1:i])
        ); 
    end
endgenerate

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign CYINIT   = 1;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign CI       = 1;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign DI[1]    = O[0];
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign S[1]     = 0;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign S[0]     = CO[1];
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign DI[0]    = CO[1];
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign DI[3:2]  = 0;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//assign S[3:2]   = 0;
//// -----------------------

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
CARRY4 STR (
   .CO      (CO),           // 4-bit carry out
   .O       (O),            // 4-bit carry chain XOR data out
   .CI      (CI),           // 1-bit carry cascade input
   .CYINIT  (CYINIT),       // 1-bit carry initialization
   .DI      (DI),           // 4-bit carry-MUX data in
   .S       (S)             // 4-bit carry-MUX select input
);

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
assign CYINIT   = 0;
assign S[2:0]   = c[0];
assign S[3]     = 0;
assign CI       = 1;
assign DI       = {c[2:0], 1'b0};

generate
    for (i=0; i<(LEN); i=i+1) 
    begin : stage_inst
        (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
        carrystr_mueller cmuller 
        (
            .f      (f[i]),
            .r      (r[i]),
            .clr    (clr[i]),
            .set    (set[i]),
            .c      (c[i])
        );
    end
endgenerate

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
generate
    for (i=0; i<(LEN); i=i+1) 
    begin : stage_connect
        if (i == 0)
        begin
            assign f[i] = O[LEN-1];
            assign r[i] = O[i+1];   
        end
        else if (i == (LEN-1))
        begin
            assign f[i] = O[i-1];
            assign r[i] = O[0];
        end
        else
        begin
            assign f[i] = O[i-1];
            assign r[i] = O[i+1];
        end      
    end
endgenerate

//------------------------------------------------------------------------------
// Outputs
//------------------------------------------------------------------------------
//generate
//    for (i = 0; i < 2; i=i+1) 
//    begin
//    (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//        BUFG BUFG_inst (
//           .O(clk_buf_O[i]), // 1-bit output: Clock output
//           .I(OO[i])  // 1-bit input: Clock input
//        );
//        (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//        BUFG BUFG_inst1 (
//           .O(clk_buf_OOO[i]), // 1-bit output: Clock output
//           .I(OOO[i])  // 1-bit input: Clock input
//        );
//    end
//endgenerate

// --------------------------------------------
//assign CO1_N = ~CO[1];
//assign CO2_N = ~CO[2];
//assign CO0_N = ~CO[0;

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//LDPE #(
//   .INIT(1'b1) // Initial value of latch (1'b0 or 1'b1)
//) LDPE_inst_0 (
//   .Q(DI[0]),   // Data output
//   .PRE(CO[2] & (CO1_N)), // Asynchronous clear/reset input 
//   .D(0),       // Data input
//   .G(CO2_N),      // Gate input
//   .GE(CO[1])       // Gate enable input
//);
//// -----------------------------

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//LDPE #(
//   .INIT(1'b0) // Initial value of latch (1'b0 or 1'b1)
//) LDPE_inst_1 (
//   .Q(DI[1]),   // Data output
//   .PRE(CO[0] & (CO2_N)), // Asynchronous clear/reset input
//   .D(0),       // Data input
//   .G(CO0_N),      // Gate input
//   .GE(CO[2])       // Gate enable input
//);

//// -----------------------------
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//LDPE #(
//   .INIT(1'b1) // Initial value of latch (1'b0 or 1'b1)
//) LDPE_inst_2 (
//   .Q(DI[2]),   // Data output
//   .PRE(CO[1] & (CO0_N)), // Asynchronous clear/reset input
//   .D(0),       // Data input
//   .G(CO1_N),      // Gate input
//   .GE(CO[0])       // Gate enable input
//);



endmodule
