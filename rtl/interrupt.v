module interrupt(
	input wire sys_clk,
	input wire sys_rst_n,
	input wire int_en, 
	input wire [63:0] cnt,
	input wire [63:0] cmp_val,
	input wire int_clr,
	
	output reg int_st,
	output wire tim_int
);
wire int_set;

assign int_set = (cnt == cmp_val);
assign tim_int = int_st & int_en;

always @(posedge sys_clk or negedge sys_rst_n) begin
	if(!sys_rst_n) begin
		int_st <= 1'b0;
	end
	else if(int_clr) begin
		int_st <= 1'b0;
	end
       	else if (int_set)begin
		int_st <= 1'b1;
	end
end
endmodule
