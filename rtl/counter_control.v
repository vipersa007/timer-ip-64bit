module counter_control(
	input wire sys_rst_n,
	input wire sys_clk,
	input wire div_en,
	input wire [3:0] div_val,
	input wire dbg_mode,
	input wire just_turn_off,
	input wire halt_req,
	input wire timer_en,
	
	output wire cnt_clr,
	output wire  cnt_en,
	output wire halt_ack	
);

wire halt_active;
wire tick;
wire [8:0] cnt_limit;
reg  [7:0] div_cnt;
wire div_mode;
wire reach_limit;

assign halt_active 	= halt_req & dbg_mode;
assign div_mode 	= timer_en && div_en && ~(div_val==4'd0);
assign cnt_limit 	= (9'd1 << div_val) - 1;
assign reach_limit 	= ({1'b0,div_cnt} == cnt_limit);
assign halt_ack 	= halt_active;
assign cnt_clr		= just_turn_off;

always @(posedge sys_clk or negedge sys_rst_n) begin
	if(!sys_rst_n) begin
		div_cnt <= 8'd0;
	end
	else if(just_turn_off) begin
		div_cnt <= 8'd0;
	end
	else if(!div_mode) begin
		div_cnt <= 8'd0;
	end
	else if(halt_active) begin
		div_cnt <= div_cnt;
	end
	else if(reach_limit) begin
		div_cnt <= 8'd0;
	end
	else 	div_cnt <= div_cnt + 8'd1;
end

assign tick		= !timer_en		? 1'b0:
			   halt_active		? 1'b0:
			  !div_en		? 1'b1: 
			  (div_val == 4'd0) 	? 1'b1: reach_limit; 
assign cnt_en		= tick;

endmodule
