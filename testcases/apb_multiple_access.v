task run_test;
begin
	start_test("apb_multiple_access");
	//1. Multiple writes to different registers
	apb_write(TCR_ADDR, 32'h0000_0802, 4'b1111, 1'b0,
		"multi_access: write TCR");
	apb_write(TCMP0_ADDR, 32'h1234_5678, 4'b1111, 1'b0,
		"multi_access: write TCMP0");
	apb_write(TCMP1_ADDR, 32'h8765_4321, 4'b1111, 1'b0,
		"multi_access: write TCMP1");
	$display("=====================================");
	
	//2. readback
	apb_read_check(TCR_ADDR, 32'h0000_0802, 1'b0,
		"multi_access: TCR readback");
	apb_read_check(TCMP0_ADDR, 32'h1234_5678,1'b0,
		"multi_access: TCMP0 readback");
	apb_read_check(TCMP1_ADDR, 32'h8765_4321, 1'b0,
		"multi_access: TCMP1 readback");
	$display("======================================");
	//3. Update one register not effects any others
	apb_write(TCR_ADDR, 32'h0000_0100,4'b1111, 1'b0,
		"multi_access: write TCR");
	apb_read_check(TCR_ADDR, 32'h0000_0100, 1'b0,
		"multi_access: TCR readback");
	apb_read_check(TCMP0_ADDR, 32'h1234_5678,1'b0,
		"multi_access: TCMP0 readback");
	apb_read_check(TCMP1_ADDR, 32'h8765_4321, 1'b0,
		"multi_access: TCMP1 readback");

	end_test("apb_multiple_access");
end
endtask
