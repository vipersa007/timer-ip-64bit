task run_test;
begin
	start_test("reg_init_chk");
	
	apb_read_check(TCR_ADDR,   32'h0000_0100, 1'b0, "reg_init: TCR   reset");
	apb_read_check(TDR0_ADDR,  32'h0000_0000, 1'b0, "reg_init: TDR0  reset");
	apb_read_check(TDR1_ADDR,  32'h0000_0000, 1'b0, "reg_init: TDR1  reset");
	apb_read_check(TCMP0_ADDR, 32'hFFFF_FFFF, 1'b0, "reg_init: TCMP0 reset");
	apb_read_check(TCMP1_ADDR, 32'hFFFF_FFFF, 1'b0, "reg_init: TCMP1 reset");
	apb_read_check(TIER_ADDR,  32'h0000_0000, 1'b0, "reg_init: TIER  reset");
	apb_read_check(TISR_ADDR,  32'h0000_0000, 1'b0, "reg_init: TISR  reset");
	apb_read_check(THCSR_ADDR, 32'h0000_0000, 1'b0, "reg_init: THCSR reset");

	end_test("reg_init_chk");
end
endtask
