`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/09/2024 03:04:31 PM
// Design Name: 
// Module Name: custom_ip_top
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
module custom_ip_top (
    input rstn,
    input clk,
    output [32-1:0] rnd_data, 
    input [255:0] custom_ip_ctrl_bits_i,
    output start_collection_isr,
    output stop_collection_isr,
    output [31:0] dma_read_length,
    output reg config_done,
    output valid_o,
    
    output dbg1_o,
    output dbg2_o,
    output dbg3_o,
    output dbg4_o,
    
    output deez,
    //config memory
    output reg [31:0] addrb_o,
    output reg [31:0] doutb_o,
    input [31:0] dinb_i,
    output reg [3:0] web_o,
    output reg enb_o,
    output reg rstb_o,
    output clk_o,
    
    output axis_clk_o,
    input m00_axis_tready,
    input m00_axis_tvalid
);

reg     [31:0]   str_len;
reg     [2:0]    config_state;
wire    [255:0] stra_sout;

(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *)
assign dbg1_o = custom_ip_ctrl_bits_i[1];
assign dbg2_o = trng_entropy_valid;
assign dbg3_o = valid_o;
assign dbg4_o = custom_ip_ctrl_bits_i[128];
                  
assign clk_o        = clk;
assign axis_clk_o   = clk;

assign start_collection_isr = custom_ip_ctrl_bits_i[30];
assign stop_collection_isr = custom_ip_ctrl_bits_i[31];
assign dma_read_length[31:0] = custom_ip_ctrl_bits_i[127:96];

wire       rct_fail;
wire       apt_fail;
wire [1:0] entropy_level;
wire       interval_done;
wire       health_ok;

// =========================================================================
// STR 256-bit control bus - muxed at this level
//
// Field map:
//   [0]      reset_ctrl
//   [1]      enable_ctrl
//   [9:2]    pdl_sel_ctrl
//   [10]     noise_en_ctrl  (overlaps len_ctrl[0])
//   [18:11]  len_ctrl
//   [63:32]  str_init_ctrl
//   [29:19]  phase_off_ctrl bits 
//   [30]     start_collection_int
//   [31]     end_collection_int
//   [95:64]  pdl_en_ctrl
    

str_top #(
    .STR_LEN_MAX       (32),
  
    .ACCUM_W           (10),
    .BIAS_THR          (64),
    .MIN_LENGTH        (3),
    .INIT_TOKENS       (1),
    .INIT_LENGTH       (5),
    .SETTLE_W          (4),
    .ENSURE_BUBBLE     (1),
    .RCT_MAX_RUN       (20),
    .RCT_NEAR_HIT_THR  (15),
    .APT_WINDOW_SIZE   (1024),
    .APT_CUTOFF        (598),
    .APT_NEAR_HIT_THR  (449),
    .OBS_INTERVAL_BITS  (16),
    .NEAR_HIT_WARN_THR  (50),
    .NEAR_HIT_BAD_THR   (200),
    .DITHER_STEP        (1),
    .EMERGENCY_STEP     (3)
) u_str_top (
    .clk                (clk),
    .rst_n              (rstn),
    .enable             (custom_ip_ctrl_bits_i[1]),

    // Software override - tie for auto mode, or connect to register file
    .sw_override        (custom_ip_ctrl_bits_i[0]),
    .sw_enable          (custom_ip_ctrl_bits_i[1]),
    .sw_pdl_sel         (custom_ip_ctrl_bits_i[9:2]),
    .sw_noise_en        (custom_ip_ctrl_bits_i[10]),
    .sw_ring_length     (custom_ip_ctrl_bits_i[18:11]),
    .sw_phase_target    (custom_ip_ctrl_bits_i[29:19]),
    .sw_str_init_pattern(custom_ip_ctrl_bits_i[63:32]),
    .sw_pdl_en          (custom_ip_ctrl_bits_i[95:64]),
       
    .TAP_A_IDX         (custom_ip_ctrl_bits_i[133:129]),
    .TAP_B_IDX         (custom_ip_ctrl_bits_i[138:134]),
   
    // Entropy
    .entropy_bit        (trng_entropy_bit),
    .entropy_valid      (trng_entropy_valid),

    // Health
    .health_ok          (trng_health_ok),
    .entropy_level      (trng_entropy_level),
    .rct_fail           (trng_rct_fail),
    .apt_fail           (trng_apt_fail),

    // Debug
    .ring_taps          (stra_sout),
    .dbg_ring_length    (),
    .dbg_token_count    (),
    .dbg_servo_state    (),
    .dbg_phase_lead     (),
    .dbg_dither_active  ()
);
    

reg [31:0] entropy_word;
reg [4:0]  bit_cnt;
reg        word_ready;

reg [31:0] entropy_word;
reg [5:0]  bit_cnt;
reg [31:0] output_word;
reg        word_valid;

// tvalid: only when we have a complete word AND enabled
assign valid_o = word_valid && custom_ip_ctrl_bits_i[1];
(* KEEP = "TRUE" *)
(* DONT_TOUCH = "yes" *)assign rnd_data = output_word;

wire handshake = m00_axis_tvalid && m00_axis_tready;

always @(posedge clk or negedge rstn) begin
    if (!rstn) begin
        entropy_word <= 32'd0;
        bit_cnt      <= 5'd0;
        output_word  <= 32'd0;
        word_valid   <= 1'b0;
    end else begin
        // Handshake completed - consumer took the word
        if (handshake) begin
            word_valid <= 1'b0;
        end
        // Shift in entropy bits
        if (trng_entropy_valid && !(word_valid && !handshake)) begin
            entropy_word <= {entropy_word[30:0], trng_entropy_bit};
            if (bit_cnt == 5'd31) begin
                output_word <= {entropy_word[30:0], trng_entropy_bit};
                word_valid  <= 1'b1;
                bit_cnt     <= 5'd0;
            end else begin
                bit_cnt <= bit_cnt + 5'd1;
            end
        end
    end
end

//(* KEEP = "TRUE" *)(* DONT_TOUCH = "yes" *) 
//self_timed_ring stra
//(
//    .sout           (stra_sout),
//    .custom_ip_ctrl_bits_i(custom_ip_ctrl_bits_i)
//);

genvar i;


reg [31:0] data;
always @(posedge clk or negedge rstn) begin
    if (!rstn) begin
       data <= 0;
     end
    else if(~custom_ip_ctrl_bits_i[1]) begin
        data <= 0;
    end else begin
        if(handshake)
            data <= data+1;
    end
end
//------------------------------------------------------------------------------
// Outputs
//------------------------------------------------------------------------------
//(* KEEP = "TRUE" *)
//(* DONT_TOUCH = "yes" *) assign rnd_data = data;

//always @(posedge clk or negedge rstn)
//begin
//    if (~rstn)
//    begin
//        config_state     <= 0;
//        enb_o            <= 1;
//        rstb_o           <= 0;
//        addrb_o          <= 0;
//        config_done      <= 0;
//        words            <= 0;
//        str_len          <= 0;
//        prev_config_done <= 0;
//    end
//    else 
//    begin
//        prev_config_done <= config_i;
       
//        case(config_state)
//            3'd0: 
//            begin
//                if(!config_done)
//                begin
//                    addrb_o         <= 0;
//                    config_state    <= 1;
//                end
//                else
//                begin
////                    valid_o <= 1;
//                    if(config_i && ~prev_config_done)
//                    begin
//                        config_state <= 1;
//                        words <= 0;
//                    end
//                end
//            end
            
//            3'd1: 
//            begin
//                config_done     <= 0;
//                addrb_o         <= words << 2;
//                config_state    <= 2;
//                words           <= 0;
//            end
            
//            3'd2:
//            begin
//                if(words < 25)
//                begin
////                        str_init        <= (str_init) | (datain >> ((words) * 32));
//                    str_ini_arr[25 - words - 1] <= dinb_i[31:0];
//                    addrb_o         <= (words + 1) << 2;
//                    words           <= words + 1;
//                end
//                else
//                begin
//                    str_len         <= dinb_i;
//                    config_state    <= 0;
//                    config_done     <= 1;
//                    addrb_o         <= (words + 1) << 2;
//                end
//            end
//            default:
//            begin
//                str_len         <= 0;
//                config_done     <= 0;
//                config_state    <= 0;
//            end       
//        endcase
//    end
//end        

//assign str_init = { str_ini_arr[23], 
//                    str_ini_arr[22], 
//                    str_ini_arr[21], 
//                    str_ini_arr[20], 
//                    str_ini_arr[19], 
//                    str_ini_arr[18], 
//                    str_ini_arr[17], 
//                    str_ini_arr[16]
//                  };
endmodule
