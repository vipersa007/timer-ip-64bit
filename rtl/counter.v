module counter(
	input wire sys_clk,
	input wire sys_rst_n,
	input wire cnt_en,
	input wire cnt_upd_en,
	input wire [63:0] cnt_upd,
	input wire cnt_clr,
	output reg [63:0] cnt
);

always @(posedge sys_clk or negedge sys_rst_n) begin
	if(!sys_rst_n) begin
		cnt <= 64'd0;
	end
	else if(cnt_clr) begin
		cnt <= 64'd0;
	end
	else if(cnt_upd_en) begin
		cnt <= cnt_upd;
	end
	else if(cnt_en) begin
		cnt <= cnt + 1;
	end
	else 	cnt <= cnt;
end

endmodule
