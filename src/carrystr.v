`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/28/2024 03:06:06 PM
// Design Name: 
// Module Name: carrystr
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

module carrystr#(
    parameter  LEN	= 4,
    parameter  STR_INIT	= 4'b0000
)(
    output [79:0] otpt,
    output [29:0] sb,
    input clk,
    input resetn
);

wire [LEN-1:0] set =  STR_INIT  & {(LEN){~resetn}};
wire [LEN-1:0] clr = ~STR_INIT  & {(LEN){~resetn}};

wire [2:0] clka;
wire [2:0] clkb;
wire [2:0] clkc;
wire [2:0] clkd;
wire [2:0] clke;

wire [79:0] dataa;
wire [7:0] datab;
wire [7:0] datac;
wire [7:0] datad;
wire [7:0] datae;

wire couta;
wire coutb;
wire coutc;
wire coutd;

wire [29:0] clk_all;
assign sb = clk_all;
(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true" *) assign otpt = {dataa};

genvar i;
generate
for (i=0; i < 4; i=i+1) 
    begin
        (* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)(* ALLOW_COMBINATIONAL_LOOPS = "true"*)
        carrystr_str
        #(
            .LEN        (LEN),
            .STR_INIT   (STR_INIT)
        )
        stra
        (
            .rstn       (resetn),
            .set        (set),
            .clr        (clr),
            .data       (dataa[((i+1)*8-1)-:8]),
            .data_in    (),
            .clk        (clk),
            .str_clk    (clk_all[((i+1)*4-1)-:4]),
            .str_clk_in (clk_all[((i+3)*4-1)-:4]),
            .en         (en),
            .cin        (),
            .n          (i),
            .cout       (),
            .cyinit     (i == 0? clk_all[29] : clk_all[i*4 - 1])
        );
   end
endgenerate


endmodule
