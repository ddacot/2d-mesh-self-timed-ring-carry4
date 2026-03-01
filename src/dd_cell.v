`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/12/2024 12:39:00 PM
// Design Name: 
// Module Name: genclk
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
(* KEEP = "TRUE" *)
(* DONT_TOUCH = "yes" *)
module dd_cell #( 
    parameter LATCHES = 15
)( 
    input c,
    input r,
    input set,
    input reset,
    output out,
    output sample,
    output data_meta1_o,
    output data_meta2_o,
    output ddcx_out2,
    output ddcx_out1,
    input clk
);

wire in;
wire out_1, out_2, out_3, out_4, out_5;
wire [30-1:0] c_del_line;

//genvar i;
//generate
//    for (i=1; i<LATCHES; i=i+1) 
//    begin : stage_inst
//        (* KEEP = "TRUE" *)
//        (* DONT_TOUCH = "yes" *)
//        LDCE #( .INIT(1'b0) ) 
//                 LDCE_inst (
//                   .Q(c_del_line[i]),      // Data output
//                   .CLR(0),  // Asynchronous clear/reset input
//                   .D(c_del_line[i-1]), // Data input
//                   .G(1),      // Gate input
//                   .GE(1)     // Gate enable input
//                ); 
//    end
//endgenerate

(* KEEP = "TRUE" *)
(* DONT_TOUCH = "yes" *)
assign c_del_line[0] = c;

//wire ddcx_out1, ddcx_out2;
//(* KEEP = "TRUE" *) 
//(* DONT_TOUCH = "yes" *)
//ddcx ddcx(
//    .in1(0),
//    .in2(1),
//    .out1(ddcx_out1),
//    .out2(ddcx_out2)
//);

(* KEEP = "TRUE" *) 
(* DONT_TOUCH = "yes" *)
assign out = c;//c_del_line[LATCHES-1];

//meta_detector meta_detector(
//    .data_i         (c),
//    .clk_i          (clk),
//    .error_o        (sample),
//    .data_meta1_o   (data_meta1_o),
//    .data_meta2_o   (data_meta2_o)
//);

endmodule