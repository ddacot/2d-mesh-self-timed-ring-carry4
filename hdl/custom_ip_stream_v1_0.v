
`timescale 1 ns / 1 ps

	module custom_ip_stream_v1_0 #
	(
		// Users to add parameters here
		// User parameters ends
		// Do not modify the parameters beyond this line


		// Parameters of Axi Master Bus Interface M00_AXIS
		parameter integer C_M00_AXIS_TDATA_WIDTH	= 32,
		parameter integer C_M00_AXIS_START_COUNT	= 32
	)
	(
		// Users to add ports here
		input clk_i,
		input resetn_i,
		
        input [255:0] custom_ip_ctrl_bits_i,
        output [31:0] custom_ip_ctrl_bits_o,
        output start_collection_isr,
        output stop_collection_isr,
        output [31:0] dma_read_length,
        output dbg1_o,
        output dbg2_o,
        output dbg3_o,
        output dbg4_o,
        
        output fifo_reset_o,
		// User ports ends
		
		output [31:0] addrb_o,
		output [31:0] doutb_o,
		input [31:0] dinb_i,
		output [3:0] web_o,
		output enb_o,
		output rstb_o,
		output clk_o,
		
		// Do not modify the ports beyond this line
        
		// Ports of Axi Master Bus Interface M00_AXIS
        output wire  m00_axis_aclk,
		input wire  m00_axis_aresetn,
		output wire  m00_axis_tvalid,
		output wire [C_M00_AXIS_TDATA_WIDTH-1 : 0] m00_axis_tdata,
		output wire [(C_M00_AXIS_TDATA_WIDTH/8)-1 : 0] m00_axis_tstrb,
		output wire  m00_axis_tlast,
		input wire  m00_axis_tready
	);
	
	wire [31:0] data;
	wire valid, run;
	wire m00_axis_aclk;
    
    assign fifo_reset_o = custom_ip_ctrl_bits_i[128];
	// Add user logic here
	(* KEEP = "TRUE" *)
(* DONT_TOUCH = "yes" *)
    custom_ip_top custom_ip_top(
        .addrb_o    (addrb_o),
        .doutb_o    (doutb_o),
        .dbg1_o     (dbg1_o),
        .dbg2_o     (dbg2_o),
        .dbg3_o     (dbg3_o),
        .dbg4_o     (dbg4_o),
        .dinb_i     (dinb_i),
        .web_o      (web_o),
        .enb_o      (enb_o),
        .rstb_o     (rstb_o),
        .clk_o      (clk_o),
        .rstn       (resetn_i),
        .custom_ip_ctrl_bits_i(custom_ip_ctrl_bits_i),
        .start_collection_isr(start_collection_isr),
        .stop_collection_isr(stop_collection_isr),
        .dma_read_length(dma_read_length),
        .clk        (clk_i),
        .rnd_data   (data),
        .valid_o    (valid),
        .axis_clk_o (m00_axis_aclk),
        .m00_axis_tready(m00_axis_tready),
        .m00_axis_tvalid(m00_axis_tvalid)
     );
	// User logic ends
	
    // Instantiation of Axi Bus Interface M00_AXIS
	custom_ip_stream_v1_0_M00_AXIS # ( 
		.C_M_AXIS_TDATA_WIDTH(C_M00_AXIS_TDATA_WIDTH),
		.C_M_START_COUNT(C_M00_AXIS_START_COUNT)
	) custom_ip_stream_v1_0_M00_AXIS_inst (
		.M_AXIS_ACLK(m00_axis_aclk),
		.M_AXIS_ARESETN(m00_axis_aresetn),
		.M_AXIS_TVALID(m00_axis_tvalid),
		.M_AXIS_TDATA(m00_axis_tdata),
		.M_AXIS_TSTRB(m00_axis_tstrb),
		.M_AXIS_TLAST(m00_axis_tlast),
		.M_AXIS_TREADY(m00_axis_tready),
		.custom_ip_ctrl_bits_i(custom_ip_ctrl_bits_i),
		.custom_ip_ctrl_bits_o(custom_ip_ctrl_bits_o),
		.data_in(data),
		.valid_i(valid),
		.run_i(custom_ip_ctrl_bits_i[1])
	);

	endmodule
