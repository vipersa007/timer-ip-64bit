module timer_top(
	input wire sys_clk,
	input wire sys_rst_n,
	input wire [11:0] tim_paddr,
	input wire dbg_mode,
	input wire tim_psel,
	input wire tim_pwrite,
	input wire tim_penable,
	input wire [31:0] tim_pwdata,
	input wire [3:0] tim_pstrb,
	
	output wire tim_int,
	output wire [31:0] tim_prdata,
	output wire tim_pslverr,
	output wire tim_pready

);	
//Internal wires
// 1. APB -> Register
wire 	wr_en;
wire	rd_en;

// 2. Register -> Counter control
wire	timer_en;
wire	div_en;
wire 	[3:0] div_val;
wire	halt_req;
wire	just_turn_off;

// 3. Register -> Counter
wire	cnt_upd_en;
wire 	[63:0] cnt_upd;

// 4. Register -> Interrupt
wire 	[63:0] cmp_val;
wire	int_en;
wire	int_clr;

// 5. Counter control -> Counter/Register
wire 	halt_ack;
wire	cnt_en;
wire	cnt_clr;

// 6. Interrupt -> Register
wire 	int_st;

// 7. Counter -> Interrupt/Register
wire 	[63:0] cnt;

//APB SLAVE
apb_slave u_apb_slave(
	.sys_clk(sys_clk),
	.sys_rst_n(sys_rst_n),
	
	.tim_psel(tim_psel),
	.tim_penable(tim_penable),
	.tim_pwrite(tim_pwrite),
	
	.tim_pready(tim_pready),
	
	.wr_en(wr_en),
	.rd_en(rd_en)
);
//REGISTER 
register u_register(
	.sys_clk(sys_clk),
	.sys_rst_n(sys_rst_n),
	
	.wr_en(wr_en),
	.rd_en(rd_en),

	.tim_paddr(tim_paddr),
	.tim_pwdata(tim_pwdata),
	.tim_pstrb(tim_pstrb),
	
	.cnt(cnt),
	.halt_ack(halt_ack),
	.int_st(int_st),
	
	.tim_prdata(tim_prdata),
	.tim_pslverr(tim_pslverr),
	
	.timer_en(timer_en),
	.div_en(div_en),
	.div_val(div_val),
	
	.halt_req(halt_req),
	.just_turn_off(just_turn_off),
	
	.cnt_upd_en(cnt_upd_en),
	.cnt_upd(cnt_upd),
	
	.cmp_val(cmp_val),
	.int_en(int_en),
	.int_clr(int_clr)
);
//COUNTER CONTROL
counter_control u_counter_control(
	.sys_clk(sys_clk),
	.sys_rst_n(sys_rst_n),
	
	.timer_en(timer_en),
	.div_en(div_en),
	.div_val(div_val),
	
	.halt_req(halt_req),
	.dbg_mode(dbg_mode),
	.just_turn_off(just_turn_off),
	
	.cnt_en(cnt_en),
	.cnt_clr(cnt_clr),
	.halt_ack(halt_ack)
);
//COUNTER 
counter u_counter(
	.sys_clk(sys_clk),
	.sys_rst_n(sys_rst_n),
	
	.cnt_en(cnt_en),
	.cnt_clr(cnt_clr),
	
	.cnt_upd_en(cnt_upd_en),
	.cnt_upd(cnt_upd),
	.cnt(cnt)
);
//INTERRUPT
interrupt u_interrupt(
	.sys_clk(sys_clk),
	.sys_rst_n(sys_rst_n),
	
	.cnt(cnt),
	.cmp_val(cmp_val),
	
	.int_en(int_en),
	.int_clr(int_clr),

	.int_st(int_st),
	.tim_int(tim_int)
);
endmodule
