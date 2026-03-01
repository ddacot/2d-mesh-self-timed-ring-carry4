`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2024 12:15:24 PM
// Design Name: 
// Module Name: ddcx_xnor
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

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)

module ddcx_xnor(
        in1,
      in2,
     otpt
    );


input in1;
input in2;
output [1:0] otpt;
wire CI = 0;
wire CYINIT;
wire [3:0] CO;
wire [3:0] DI;
wire [3:0] R;
wire [3:0] S;
wire [3:0] O;

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) wire in1;
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) wire in2;
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) wire [1:0] otpt;
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign otpt = {out2, out1};
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign out1 = ~(in1 | out2);
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign out2 = ~(in2 | out1);
    
endmodule
