task run_test;
begin
	start_test("reg_rw_chk");
	
	//1. TCMP0
	apb_write(TCMP0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"reg_rw: write 0 to TCMP0");
	apb_read_check(TCMP0_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: TCMP0 readback 0");
	
	apb_write(TCMP0_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"reg_rw: write FFFF_FFFF to TCMP0");
	apb_read_check(TCMP0_ADDR, 32'hFFFF_FFFF, 1'b0,
		"reg_rw: TCMP0 readback FFFF_FFFF");
	
	apb_write(TCMP0_ADDR, 32'h5555_AAAA, 4'b1111, 1'b0,
		"reg_rw: write 5555_AAAA to TCMP0");
	apb_read_check(TCMP0_ADDR, 32'h5555_AAAA, 1'b0,
		"reg_rw: TCMP0 readback 5555_AAAA");
	
	apb_write(TCMP0_ADDR, 32'hAAAA_5555, 4'b1111, 1'b0,
		"reg_rw: write AAAA_5555 to TCMP0");
	apb_read_check(TCMP0_ADDR, 32'hAAAA_5555, 1'b0,
		"reg_rw: TCMP0 readback AAAA_5555");
	$display("=====================================");	
	//2. TCMP1
	apb_write(TCMP1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"reg_rw: write 0 to TCMP1");
	apb_read_check(TCMP1_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: TCMP1 readback 0");
	
	apb_write(TCMP1_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"reg_rw: write FFFF_FFFF to TCMP1");
	apb_read_check(TCMP1_ADDR, 32'hFFFF_FFFF, 1'b0,
		"reg_rw: TCMP1 readback FFFF_FFFF");
	
	apb_write(TCMP1_ADDR, 32'h5555_AAAA, 4'b1111, 1'b0,
		"reg_rw: write 5555_AAAA to TCMP1");
	apb_read_check(TCMP1_ADDR, 32'h5555_AAAA, 1'b0,
		"reg_rw: TCMP1 readback 5555_AAAA");
	
	apb_write(TCMP1_ADDR, 32'hAAAA_5555, 4'b1111, 1'b0,
		"reg_rw: write AAAA_5555 to TCMP1");
	apb_read_check(TCMP1_ADDR, 32'hAAAA_5555, 1'b0,
		"reg_rw: TCMP1 readback AAAA_5555");
		$display("=====================================");
	//3. TCR (using different pattern for avoiding timer_en = 1 - which is
	//will be verify in pslverr testcase)
	apb_write(TCR_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"reg_rw: write TCR div_val_0");
	apb_read_check(TCR_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: TCR readback div_val_0");
	
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0,
		"reg_rw: write TCR div_val_1");
	apb_read_check(TCR_ADDR, 32'h0000_0100, 1'b0,
		"reg_rw: TCR readback div_val_1");
	
	apb_write(TCR_ADDR, 32'h0000_0202, 4'b1111, 1'b0,
		"reg_rw: write TCR div_val_2");
	apb_read_check(TCR_ADDR, 32'h0000_0202, 1'b0,
		"reg_rw: TCR readback div_val_2");
	
	apb_write(TCR_ADDR, 32'h0000_0802, 4'b1111, 1'b0,
		"reg_rw: write TCR div_val_8");
	apb_read_check(TCR_ADDR, 32'h0000_0802, 1'b0,
		"reg_rw: TCMP1 readback div_val_8");
		$display("=====================================");
	//4. TIER 	
	apb_write(TIER_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"reg_rw: write 0 to TIER");
	apb_read_check(TIER_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: TIER readback 0");
	
	apb_write(TIER_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"reg_rw: write FFFF_FFFF to TIER");
	apb_read_check(TIER_ADDR, 32'h0000_0001, 1'b0,
		"reg_rw: TIER readback 0000_0001");
	
	apb_write(TIER_ADDR, 32'h5555_AAAA, 4'b1111, 1'b0,
		"reg_rw: write 5555_AAAA to TIER");
	apb_read_check(TIER_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: TIER readback 0000_0000");
	
	apb_write(TIER_ADDR, 32'hAAAA_5555, 4'b1111, 1'b0,
		"reg_rw: write AAAA_5555 to TIER");
	apb_read_check(TIER_ADDR, 32'h0000_0001, 1'b0,
		"reg_rw: TIER readback 0000_0001");
		$display("=====================================");
	//5. THCSR
	dbg_mode = 1'b0;

	apb_write(THCSR_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"reg_rw: write 0 to THCSR");
	apb_read_check(THCSR_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: THCSR readback 0");
	
	apb_write(THCSR_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"reg_rw: write FFFF_FFFF to THCSR");
	apb_read_check(THCSR_ADDR, 32'h0000_0001, 1'b0,
		"reg_rw: THCSR readback 0000_0001");
	
	apb_write(THCSR_ADDR, 32'h5555_AAAA, 4'b1111, 1'b0,
		"reg_rw: write 5555_AAAA to THCSR");
	apb_read_check(THCSR_ADDR, 32'h0000_0000, 1'b0,
		"reg_rw: THCSR readback 0000_0000");
	
	apb_write(THCSR_ADDR, 32'hAAAA_5555, 4'b1111, 1'b0,
		"reg_rw: write AAAA_5555 to THCSR");
	apb_read_check(THCSR_ADDR, 32'h0000_0001, 1'b0,
		"reg_rw: THCSR readback 0000_0001");

	end_test("reg_rw_chk");
end
endtask
