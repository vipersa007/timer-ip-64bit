task run_test;
	begin
	start_test("reg_reserved_chk");
	//=================RESERVED BITS===========================
	//1. TCR reserved bit
	apb_write(TCR_ADDR, 32'hFFFF_F802, 4'b1111, 1'b0, 
		"reserved: write TCR reserved bits");
	apb_read_check(TCR_ADDR, 32'h0000_0802, 1'b0,
		"reserved: TCR readback 0000_0802");
	$display("========================================================");
	//2. TIER reserved bit
	apb_write(TIER_ADDR, 32'hFFFF_F802, 4'b1111, 1'b0, 
		"reserved: write TIER reserved bits");
	apb_read_check(TIER_ADDR, 32'h0000_0000, 1'b0,
		"reserved: TIER readback 0000_0000");
		$display("========================================================");
	//3. TISR reserved bit	
	apb_write(TISR_ADDR, 32'hFFFF_F802, 4'b1111, 1'b0, 
		"reserved: write TISR reserved bits");
	apb_read_check(TISR_ADDR, 32'h0000_0000, 1'b0,
		"reserved: TISR readback 0000_0000");
		$display("========================================================");
	//4. THCSR reserved bit
	dbg_mode = 1'b0;
	apb_write(THCSR_ADDR, 32'hFFFF_F802, 4'b1111, 1'b0, 
		"reserved: write THCSR reserved bits");
	apb_read_check(THCSR_ADDR, 32'h0000_0000, 1'b0,
		"reserved: THCSR readback 0000_0000");
	//===================RESERVED ADDRESS====================
	
	//Set known value for  legal address
	$display("========================================================");
	apb_write(TCR_ADDR, 32'h0000_0802, 4'b1111, 1'b0,
		"reserved addr: set TCR known value");
	$display("========================================================");
	apb_write(TCMP0_ADDR, 32'h1234_5678, 4'b1111, 1'b0,
		"reserved addr: set TCMP0 known value");
	$display("========================================================");
	apb_write(TCMP1_ADDR, 32'h8765_4321, 4'b1111, 1'b0,
		"reserved addr: set TCMP1 known value");
	$display("========================================================");
	apb_write(TIER_ADDR, 32'h0000_0001, 4'b1111, 1'b0,
		"reserved addr: set TIER known value");
	$display("========================================================");
	dbg_mode = 1'b0;
	apb_write(THCSR_ADDR, 32'h0000_0001, 4'b1111, 1'b0,
		"reserved addr: set THCSR known value");
	
	//Reserved aligned address
	$display("========================================================");
	apb_write(12'h020, 32'h1357_2468, 4'b1111, 1'b0,
		"reserved addr: write reserved aligned 0x020");
	apb_read_check(12'h020,32'h0000_0000,1'b0, 
		"reserved addr: read reserved aligned 0x020");	
	$display("========================================================");
	
	//Reserved unaligned address
	apb_write(12'h002, 32'h1837_5218, 4'b1111, 1'b0,
		"reserved addr: write reserved unaligned 0x002");
	apb_read_check(12'h002,32'h0000_0000,1'b0, 
		"reserved addr: read reserved unaligned 0x002");	
	$display("========================================================");

	//check legal register unchanged
	apb_read_check(TCR_ADDR, 32'h0000_0802, 1'b0,
		"reserved addr: TCR unchanged");
	
	apb_read_check(TCMP0_ADDR, 32'h1234_5678, 1'b0,
		"reserved addr: TCMP0 unchanged");
	
	apb_read_check(TCMP1_ADDR, 32'h8765_4321, 1'b0,
		"reserved addr: TCMP1 unchanged");
	
	apb_read_check(TIER_ADDR, 32'h0000_0001, 1'b0,
		"reserved addr: TIER unchanged");
	
	apb_read_check(TISR_ADDR, 32'h0000_0000, 1'b0,
		"reserved addr: TISR unchanged");
	
	apb_read_check(THCSR_ADDR, 32'h0000_0001, 1'b0,
		"reserved addr: THCSR unchanged");

	end_test("reg_reserved_chk");
end
endtask
