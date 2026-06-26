task drive_raw_one_cycle;
	input		psel;
	input		pwrite;
	input		penable;
	input [11:0] 	addr;
	input [31:0]	data;
	input [3:0] 	strb;
	input [1023:0]	name;
begin
	@(posedge sys_clk);
	#1;
	tim_psel	= psel;
	tim_pwrite	= pwrite;
	tim_penable	= penable;
	tim_paddr	= addr;
	tim_pwdata	= data;
	tim_pstrb	= strb;

	$display("[INFO][RAW APB] %0s | psel = %b pwrite = %b penable = %b | addr = 0x%03h data = 0x%08h pstrb = %b",
		name, psel, pwrite, penable, addr, data, strb);
	@(posedge sys_clk);
	#1;
	apb_idle();
end
endtask

task run_test;
	begin
		//use default value of tcmp0 for checking
		apb_read_check(TCMP0_ADDR, 32'hFFFF_FFFF, 1'b0,
			"apb_protocol: TCMP0 default value");
		$display("===================================================");
		
		//Invalid control + Invalid transfer
		// Psel = 0 Penalbe = 1
		drive_raw_one_cycle(1'b0, 1'b1, 1'b1, TCMP0_ADDR, 32'hAAAA_0001, 4'b1111,
			"apb_protocol: PSEL0 PENABLE1 no select");
		apb_read_check(TCMP0_ADDR, 32'hFFFF_FFFF, 1'b0,
			"apb_protocol: TCMP0 unchanged after psel0");
		$display("===================================================");
		
		//Psel = 1 Penable = 0
		drive_raw_one_cycle(1'b1, 1'b1, 1'b0, TCMP0_ADDR, 32'hBBBB_0002, 4'b1111,
			"apb_protocol: PSEL1 PENABLE0 setup only ");
		apb_read_check(TCMP0_ADDR, 32'hFFFF_FFFF, 1'b0,
			"apb_protocol: TCMP0 unchanged after setup only");	
		$display("===================================================");
		
		//legal write and read
		apb_write(TCMP0_ADDR, 32'hCAFE_BABE, 4'b1111, 1'b0,
			"apb_protocol: legal write TCMP0");
		apb_read_check(TCMP0_ADDR, 32'hCAFE_BABE, 1'b0,
			"apb_rpotocol: legal read TCMP0");
	end
endtask
