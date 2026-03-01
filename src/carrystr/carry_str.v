`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2024 07:29:04 PM
// Design Name: 
// Module Name: carry_str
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


module carry_str#(
    parameter  LEN	= 4,
    parameter  STR_INIT	= 4'b0000
)(
    output [3:0] str_clk,
    input [3:0] clr,
    input [3:0] set
    );
    
wire CI;
wire [1:0] n;
wire CYINIT;
wire [3:0] CO;
wire [3:0] DI;
wire [3:0] R;
wire [3:0] S;
wire [3:0] O;  
wire [3:0] c;
wire [3:0] f;
wire [3:0] r;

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
assign S[2:0]   = 1;
assign S[3]     = 0;
assign CI       = O[0];
assign DI       = c;
assign str_clk  = O;

genvar i;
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
    
endmodule
