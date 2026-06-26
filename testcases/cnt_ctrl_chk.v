task run_test;
	begin
	start_test("cnt_ctrl_chk");
	//1. reset counter	
	apb_write(TDR0_ADDR, 32'h0000_0000,4'b1111, 1'b0,
		"cnt_ctrl: TDR0 reset");
	apb_write(TDR1_ADDR, 32'h0000_0000,4'b1111, 1'b0,
		"cnt_ctrl: TDR1 reset");
	$display("========================================================");
	
	//2. Load low word through TDR0
	apb_write(TDR0_ADDR, 32'h89AB_CDEF, 4'b1111, 1'b0,
	       "cnt_ctr: load TDR0 low word");	
	apb_read_check(TDR0_ADDR, 32'h89AB_CDEF, 1'b0,
		"cnt_ctr: TDR0 load word readback");
	apb_read_check(TDR1_ADDR, 32'h0000_0000, 1'b0,
		"cnt_ctr: TDR1 unchanged after load TDR0");
	$display("========================================================");
	
	//3. Load high word through TDR1
	apb_write(TDR1_ADDR, 32'h0123_4567, 4'b1111, 1'b0,
	       "cnt_ctr: load TDR1 high word");	
	apb_read_check(TDR0_ADDR, 32'h89AB_CDEF, 1'b0,
		"cnt_ctr: TDR0 preserved after TDR1 load");
	apb_read_check(TDR1_ADDR, 32'h0123_4567, 1'b0,
		"cnt_ctr: TDR1 high word readback");
	$display("========================================================");
	
	//4. Counter hold when timer_en = 0
	repeat (3) @(posedge sys_clk);
	apb_read_check(TDR0_ADDR, 32'h89AB_CDEF, 1'b0,
		"cnt_ctr: TDR0 hold whhen timer_en = 0");
	apb_read_check(TDR1_ADDR, 32'h0123_4567, 1'b0,
		"cnt_ctr: TDR1 hold when timer_en = 0");
	$display("========================================================");
	
	//5. Counter clear when timer_en changes 1 -> 0
	apb_write(TCR_ADDR, 32'h0000_0101, 4'b1111, 1'b0,
		"cnt_ctr: start timer");
	
	repeat (3) @(posedge sys_clk);	
	
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0,
		"cnt_ctrl: stop timer");
	
	repeat (2) @(posedge sys_clk);
	apb_read_check(TDR0_ADDR, 32'h0000_0000, 1'b0,
		"cnt_ctr: TDR0 reset");
	apb_read_check(TDR1_ADDR, 32'h0000_0000, 1'b0,
		"cnt_ctr: TDR1 reset");

	end_test("cnt_ctrl_chk");
	end
endtask
