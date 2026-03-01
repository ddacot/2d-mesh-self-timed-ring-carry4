`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/30/2024 05:22:25 PM
// Design Name: 
// Module Name: carrystr_mueller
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

module carrystr_mueller(
    input f,
    input r,
    input clr,
    input set,
    output c
);
    
//------------------------------------------------------------------------------
//
// Muller C-gate main logic
//
//------------------------------------------------------------------------------
//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
//wire [4:0] del;
//assign del[0] = c_tmp;

//genvar i;
//generate
//    for (i = 1; i < 5; i=i+1) 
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

assign c = c_tmp; //del[4];

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
LUT5 #(
   .INIT(64'hFFFF4054FFFF4054) // Specify LUT Contents
) LUT6_2_inst (
   .O(c_tmp), // 1-bit LUT6 output
   .I0(clr), // 1-bit LUT input
   .I1(f), // 1-bit LUT input
   .I2(c_tmp), // 1-bit LUT input
   .I3(r), // 1-bit LUT input
   .I4(set) // 1-bit LUT input
//   .I5(set) // 1-bit LUT input

);

endmodule
