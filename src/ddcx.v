`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/09/2024 05:56:34 PM
// Design Name: 
// Module Name: ddcx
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
module ddcx(
      in1,
      in2,
      clk,
      rstn,
     otpt
);

input in1;
input rstn;
input in2;
input clk;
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

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign otpt = {out1, out2};
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign out1 = (in1 ^ out2);
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign out2 = (in2 ^ out1);
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign out3 = (out1 ^ out4);
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign out4 = (out2 ^ out3);

//LUT6_2 #(
//   .INIT(64'h0000000000000000) // Specify LUT Contents
//) LUT6_2_inst (
//   .O6(out2), // 1-bit LUT6 output
//   .O5(out1), // 1-bit lower LUT5 output
//   .I0(in1), // 1-bit LUT input
//   .I1(in2), // 1-bit LUT input
//   .I2(out2), // 1-bit LUT input
//   .I3(1), // 1-bit LUT input
//   .I4(0), // 1-bit LUT input
//   .I5(out1)  // 1-bit LUT input (fast MUX select only available to O6 output)
//);

//assign S[1]  = 0;
//assign DI[0] = 0;
//assign DI[1] = out2;
//assign DI[3] = out1;

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//assign CYINIT = in2;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//assign S[0] = out1;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//assign out2 = O[0];

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//assign S[3] = in1;
//assign S[2] = 0;
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//assign DI[2] = out2; 
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *)
//assign out1 = O[3];

//assign CYINIT   = 1;
//assign CI       = 0;
//assign DI[1]    = O[0];
//assign S[1]     = 0;
//assign S[0]     = CO[1];
//assign DI[0]    = CO[1];
//assign DI[3:2]  = 0;
//assign S[3:2]   = 0;

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//CARRY4 CARRY4_inst (
//   .CO      (CO),           // 4-bit carry out
//   .O       (O),            // 4-bit carry chain XOR data out
//   .CI      (CI),           // 1-bit carry cascade input
//   .CYINIT  (CYINIT),       // 1-bit carry initialization
//   .DI      (DI),           // 4-bit carry-MUX data in
//   .S       (S)             // 4-bit carry-MUX select input
//);

endmodule