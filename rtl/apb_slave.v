module apb_slave(
	input  wire  sys_clk,
	input  wire  sys_rst_n,
	input  wire  tim_psel,
	input  wire  tim_penable,
	input  wire  tim_pwrite,

	output wire  tim_pready,
	output wire  wr_en,
	output wire  rd_en
);

wire apb_access, apb_done;
reg wait_seen;

assign apb_access = tim_penable & tim_psel;

	always @(posedge sys_clk or negedge sys_rst_n) begin
		if(!sys_rst_n) begin
			wait_seen <= 1'b0;
		end else if (!apb_access) begin
			wait_seen <= 1'b0;
		end else begin
			wait_seen <= 1'b1;
		end
end

assign tim_pready = apb_access & wait_seen;
assign apb_done   = tim_pready & apb_access;
assign wr_en	  = apb_done   & tim_pwrite;
assign rd_en      = apb_done   & ~tim_pwrite;	

endmodule

