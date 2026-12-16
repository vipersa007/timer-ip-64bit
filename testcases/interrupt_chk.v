task run_test;
begin
	start_test("interrupt_chk");
	//1. Configure compare value = 0x10
	apb_write(TCMP0_ADDR, 32'h0000_0010, 4'b1111, 1'b0,
		"interrupt: write TCMP0");
	apb_write(TCMP1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"interrupt: write TCMP1");
	apb_read_check(TCMP0_ADDR, 32'h0000_0010, 1'b0,
		"interrupt: tcmp0 readback");
	apb_read_check(TCMP1_ADDR, 32'h0000_0000, 1'b0,
		"interrupt: tcmp1 readback");
	$display("=============================================");
	
	//2. Load counter = 0, keep int disable
	apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"interrupt: load TDR0");
	apb_write(TDR1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"interrupt: load TDR1");
	apb_write(TIER_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"interrupt: keep int_en = 0");
	$display("=============================================");
	
	//3. Start timer with int_en = 0
	apb_write(TCR_ADDR, 32'h0000_0101, 4'b1111, 1'b0,
		"interrupt: start timer");

	repeat (15) @(posedge sys_clk);
	apb_read_check(TISR_ADDR, 32'h0000_0001, 1'b0,
		"interrupt: TISR set by compare");
	check_equal_1("interrupt: tim_int masked when int_en = 0",
		tim_int, 1'b0);
	$display("=============================================");
	
	//4. Enalble interrupt 
	apb_write(TIER_ADDR, 32'h0000_0001, 4'b1111, 1'b0,
		"interrupt: enable int_en");
	apb_read_check(TIER_ADDR, 32'h0000_0001,1'b0,
		"interrupt: TIER int_en readback");
	check_equal_1("interrupt: tim_int asserted when tim_en = 1",
		tim_int, 1'b1);
	$display("=============================================");

	//5. RW1C: write 0 not clear TISR[0]
	apb_write(TISR_ADDR,32'h0000_0000, 4'b1111, 1'b0,
		"interrupt: write 0 to TISR");
	apb_read_check(TISR_ADDR, 32'h0000_0001, 1'b0,
		"interrupt: TISR not cleared by writing 0");
	check_equal_1("interrupt: tim_int still asserted",
		tim_int, 1'b1);
	$display("=============================================");
	
	//6. Rw1C: write 1 to clear TISR[0]
	apb_write(TISR_ADDR,32'h0000_0001, 4'b1111, 1'b0,
		"interrupt: write 1 to TISR");
	apb_read_check(TISR_ADDR, 32'h0000_0000, 1'b0,
		"interrupt: TISR cleared by writing 1");
	check_equal_1("interrupt: tim_int deasserted",
		tim_int, 1'b0);

	end_test("interrupt_chk");
end
endtask
