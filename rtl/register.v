module register(
	input wire sys_clk,
	input wire sys_rst_n,
	input wire wr_en,
	input wire rd_en,
	input wire [3:0]  tim_pstrb,
	input wire [31:0] tim_pwdata,
	input wire [11:0] tim_paddr,
	input wire halt_ack,
	input wire int_st,	
	input wire [63:0] cnt,
	
	output wire tim_pslverr,
	output reg [31:0] tim_prdata,
	output wire timer_en,
	output wire just_turn_off,
	output wire [3:0] div_val,
	output wire div_en,
	output wire halt_req,
	output wire int_en,
	output wire int_clr,
	output wire [63:0] cmp_val,
	output wire  cnt_upd_en,
	output reg  [63:0] cnt_upd
);
localparam TCR_ID     = 3'd0; 
localparam TDR0_ID    = 3'd1;
localparam TDR1_ID    = 3'd2;
localparam TCMP0_ID   = 3'd3;
localparam TCMP1_ID   = 3'd4;
localparam TIER_ID    = 3'd5;
localparam TISR_ID    = 3'd6;
localparam THCSR_ID   = 3'd7;


// 1. REGISTER STORAGE
reg [31:0] tcr_q;
reg [31:0] tcmp0_q;
reg [31:0] tcmp1_q;
reg [31:0] tier_q;
reg [31:0] thcsr_q;
//TDR0 = cnt[31:0] - TDR1 = cnt[63:32]

// 2. ADDRESS DECODER//
wire [7:0] reg_sel;

assign reg_sel[TCR_ID] 		= (tim_paddr == 12'h000);
assign reg_sel[TDR0_ID] 	= (tim_paddr == 12'h004);
assign reg_sel[TDR1_ID]		= (tim_paddr == 12'h008);
assign reg_sel[TCMP0_ID] 	= (tim_paddr == 12'h00C);
assign reg_sel[TCMP1_ID]	= (tim_paddr == 12'h010);
assign reg_sel[TIER_ID]		= (tim_paddr == 12'h014);
assign reg_sel[TISR_ID]		= (tim_paddr == 12'h018);
assign reg_sel[THCSR_ID]	= (tim_paddr == 12'h01C);

// 3. WRITE/READ Select Logic
wire [7:0] reg_wr;
wire [7:0] reg_rd;
assign reg_wr 	= {8{wr_en}} & reg_sel;
assign reg_rd	= {8{rd_en}} & reg_sel;

// 4. WRITE STROBE MASK
reg  [31:0] old_reg_data;
wire [31:0] new_reg_data;
wire [31:0] new_tcr_data;

function [31:0] apply_wstrb;
	input [31:0] old_data;
	input [31:0] wr_data;
	input [3:0] strb;
	begin
		apply_wstrb[7:0]   = strb[0] ? wr_data[7:0]   : old_data[7:0];
		apply_wstrb[15:8]  = strb[1] ? wr_data[15:8]  : old_data[15:8];
		apply_wstrb[23:16] = strb[2] ? wr_data[23:16] : old_data[23:16];
		apply_wstrb[31:24] = strb[3] ? wr_data[31:24] : old_data[31:24];
	end
endfunction

always @(*) begin
	case(1'b1)
		reg_sel[TCR_ID]		: old_reg_data = tcr_q;
		reg_sel[TDR0_ID]	: old_reg_data = cnt[31:0];
		reg_sel[TDR1_ID]	: old_reg_data = cnt[63:32];
		reg_sel[TCMP0_ID]	: old_reg_data = tcmp0_q;
		reg_sel[TCMP1_ID]	: old_reg_data = tcmp1_q;
		reg_sel[TIER_ID]	: old_reg_data = {31'b0,tier_q[0]};
		reg_sel[TISR_ID]	: old_reg_data = {31'b0,int_st};
		reg_sel[THCSR_ID]	: old_reg_data = {30'b0,halt_ack,thcsr_q[0]};
		default 		: old_reg_data = 32'd0;
	endcase
end

assign new_reg_data = apply_wstrb(old_reg_data,tim_pwdata,tim_pstrb);
assign new_tcr_data = apply_wstrb(tcr_q,tim_pwdata,tim_pstrb);

// 5. ERROR LOGIC
wire invalid_div_val;
wire change_div_while_running;
wire raw_error;

wire [7:0] reg_wr_commit; //check if has write error then others signals won't update

assign invalid_div_val = (reg_wr[TCR_ID] && new_reg_data[11:8] > 4'd8  && tim_pstrb[1]);
assign change_div_while_running = reg_wr[TCR_ID] && tcr_q[0]    &&
				(
				  (new_tcr_data[1] != tcr_q[1]) ||  
				  (new_tcr_data[11:8]  != tcr_q[11:8])
			  	);

assign raw_error = invalid_div_val || change_div_while_running;
assign reg_wr_commit = {8{~raw_error}} & reg_wr; 
assign tim_pslverr = raw_error;

// 6. REGISTER BANK
	always @(posedge sys_clk or negedge sys_rst_n) begin
		if(!sys_rst_n) begin
			tcr_q 	<= {20'h0,4'b0001,8'b0};
			tcmp0_q <= 32'hFFFF_FFFF;
			tcmp1_q <= 32'hFFFF_FFFF;
			tier_q 	<= 32'h0;
			thcsr_q	<= 32'h0;
		end
		else begin
		if(reg_wr_commit[TCR_ID]) begin
			tcr_q <= {20'b0, new_reg_data[11:8], 6'b0, new_reg_data[1:0]};
		end
		
		if(reg_wr_commit[TCMP0_ID]) begin
			tcmp0_q <= new_reg_data;
		end
		
		if(reg_wr_commit[TCMP1_ID]) begin
			tcmp1_q <= new_reg_data;
		end

		if(reg_wr_commit[TIER_ID]) begin
			tier_q <= {31'b0,new_reg_data[0]};
		end
		
		if(reg_wr_commit[THCSR_ID]) begin
			thcsr_q <= {31'b0,new_reg_data[0]};
		end	
	end
end
//Output signals to sending for counter control and counter
always @(*) begin
	cnt_upd = cnt;
	if(reg_wr_commit[TDR0_ID]) begin
		cnt_upd = {cnt[63:32], new_reg_data};
	end
	else if(reg_wr_commit[TDR1_ID]) begin
		cnt_upd = {new_reg_data, cnt[31:0]};
	end
end

assign cnt_upd_en 	= reg_wr_commit[TDR0_ID] || reg_wr_commit[TDR1_ID];
assign just_turn_off    = tcr_q[0] && ~new_reg_data[0] && reg_wr_commit[TCR_ID];
assign halt_req		= thcsr_q[0];
assign div_en		= tcr_q[1];
assign timer_en		= tcr_q[0];
assign div_val		= tcr_q[11:8];
assign int_clr		= tim_pstrb[0] && reg_wr_commit[TISR_ID] && tim_pwdata[0];
assign int_en		= tier_q[0];
assign cmp_val		= {tcmp1_q,tcmp0_q};

// 7. READ MUX
 always @(*) begin
	case(1'b1)
		reg_rd[TCR_ID]		: tim_prdata = tcr_q;
		reg_rd[TDR0_ID]		: tim_prdata = cnt[31:0];
		reg_rd[TDR1_ID]		: tim_prdata = cnt[63:32];
		reg_rd[TCMP0_ID]	: tim_prdata = tcmp0_q;
		reg_rd[TCMP1_ID]	: tim_prdata = tcmp1_q;
		reg_rd[TIER_ID]		: tim_prdata = {31'b0,tier_q[0]};
		reg_rd[TISR_ID]		: tim_prdata = {31'b0,int_st};
		reg_rd[THCSR_ID]	: tim_prdata = {30'b0,halt_ack,thcsr_q[0]};
		default 		: tim_prdata = 32'd0;
	endcase
end
endmodule
