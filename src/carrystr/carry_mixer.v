 
 module carry_mixer(
    input [7:0] data_i,
    output [7:0] data_o
 );
 
 CARRY4 XOR (
           .CO      ({data_o[0],   data_o[2], data_o[4], data_o[6]}),                     // 4-bit carry out
           .O       ({data_o[1], data_o[3], data_o[5], data_o[7]}),                     // 4-bit carry chain XOR data out
           .CI      (0), // 1-bit carry cascade input
           .CYINIT  (0), // 1-bit carry initialization
           .DI      ({data_i[1], data_i[3], data_i[5], data_i[7]}),             // 4-bit carry-MUX data in
           .S       ({data_i[0], data_i[2], data_i[4], data_i[6]})              // 4-bit carry-MUX select input
        );
endmodule