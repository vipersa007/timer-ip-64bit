module test_bench;
	reg 	   sys_clk;
	reg 	   sys_rst_n;
	reg	   dbg_mode;

	reg 	   tim_psel;
	reg 	   tim_penable;
	reg 	   tim_pwrite;
	reg [11:0] tim_paddr;
        reg [31:0] tim_pwdata;
	reg [3:0]  tim_pstrb;

	wire [31:0]tim_prdata;
	wire 	   tim_pready;
	wire	   tim_pslverr;
	wire	   tim_int;

	integer	total_check;
	integer	fail_count;
	integer	pass_count;
	integer tc_fail_before;

//==============ADDRES MAP==============/
localparam TCR_ADDR	= 12'h000;
localparam TDR0_ADDR	= 12'h004;
localparam TDR1_ADDR	= 12'h008;
localparam TCMP0_ADDR	= 12'h00C;
localparam TCMP1_ADDR	= 12'h010;
localparam TIER_ADDR	= 12'h014;
localparam TISR_ADDR	= 12'h018;
localparam THCSR_ADDR	= 12'h01C;
//============DUT instance===============/ 
	timer_top dut(
		.sys_clk(sys_clk),
		.sys_rst_n(sys_rst_n),
		.dbg_mode(dbg_mode),
		
		.tim_psel(tim_psel),
		.tim_penable(tim_penable),
		.tim_pwrite(tim_pwrite),
		.tim_paddr(tim_paddr),
		.tim_pwdata(tim_pwdata),
		.tim_pstrb(tim_pstrb),
		
		.tim_prdata(tim_prdata),
		.tim_pready(tim_pready),
		.tim_pslverr(tim_pslverr),
		.tim_int(tim_int)
	);
//==========CLock and Reset=============/
//clk	
initial begin
	sys_clk = 1'b0;
	forever #25 sys_clk = ~sys_clk;
	end
//rst
task reset_dut;
begin
	sys_rst_n 	= 1'b0;
	dbg_mode	= 1'b0;
	apb_idle();
	
	repeat(2) @(posedge sys_clk);
	#1;
	sys_rst_n	= 1'b1;	
end
endtask
//=============TESTCASE LOG===========//
task start_test;
	input [1023:0] name;
begin
	tc_fail_before	= fail_count;

	$display("===========================================");
	$display("START TESTCASE: %0s", name);
	$display("===========================================");
end
endtask
//
task end_test;
	input [1023:0] name;
begin
	$display("=======================================");

	if(tc_fail_before !== fail_count) begin
		$display("END TESTCASE: %0s --- [FAIL], new fail = %0d",
			name,fail_count - tc_fail_before);
	end
	else begin
		$display("END TESTCASE: %0s --- [PASS]",name);
	end
end
endtask

//==============CHECKER===============//
task check_equal_32;
	input [1023:0]  name;
	input [31:0]	actual;
	input [31:0]	expected;
begin
	total_check	= total_check + 1;

	if(actual !== expected) begin
		fail_count = fail_count + 1;
		$display("[FAIL] %0s | actual = 0x%08h expected = 0x%08h",
			name, actual, expected);
	end
	else begin
		pass_count = pass_count + 1;
		$display("[PASS] %0s | actual = 0x%08h expected = 0x%08h",
			name, actual, expected);
	end
end
endtask
//
task check_equal_1;
	input [1023:0]  name;
	input 		actual;
	input 		expected;
begin
	total_check	= total_check + 1;
	if(actual !== expected) begin
		fail_count = fail_count + 1;
		$display("[FAIL] %0s | actual = %0h expected = %0h",
			name, actual, expected);
	end
	else begin
		pass_count = pass_count + 1;
		$display("[PASS] %0s | actual = %0h expected = %0h",
			name, actual, expected);
	end
end
endtask
//
task check_pslverr;
	input [1023:0]  name;
	input 		expected_err;
begin	
	total_check 	= total_check + 1;
	if (tim_pslverr !== expected_err) begin
		fail_count 	= fail_count + 1;
		$display("[FAIL] %0s |  PSLVERR  actual = %0b expected = %0b time = %0t",
			name, tim_pslverr, expected_err, $time);
	end
	else begin
		pass_count	= pass_count + 1;	
		$display("[PASS] %0s |  PSLVERR  actual = %0b expected = %0b time = %0t",
			name, tim_pslverr, expected_err, $time);
	end	
end
endtask


//=====================APB TASK=================//
task apb_idle;
	begin
	tim_psel	= 1'b0;
	tim_penable	= 1'b0;
	tim_pwdata	= 32'h0000_0000;
	tim_pwrite	= 1'b0;
	tim_pstrb	= 4'b0000;
	tim_paddr	= 12'h000;
	end
endtask
//
task apb_write;
	input [11:0]  	addr;
	input [31:0]  	data;
	input [3:0]   	strb;
	input 	      	exp_err;
	input [1023:0]	name;	
begin
	//SETUP PHASE
	@(posedge sys_clk);
	#1;
	tim_psel	= 1'b1;
	tim_pwrite	= 1'b1;
	tim_penable	= 1'b0;
	tim_paddr	= addr;
	tim_pwdata	= data;
	tim_pstrb	= strb;
	
	//ACCESS PHASE
	@(posedge sys_clk);
	#1;
	tim_penable	= 1'b1;
	while(tim_pready !== 1'b1) begin
		@(posedge sys_clk);
		#1;
	end
	
	check_pslverr(name,exp_err);
	$display("[APB WRITE] %0s | time = %0t addr = 0x%03h data = 0x%08h strb = %b",
		name, $time, addr, data, strb);
	
	//IDLE 
	@(posedge sys_clk);
	#1;
	apb_idle();

end
endtask
//
task apb_read;
	input  [11:0]  	addr;
	output [31:0]	data;
	input 	      	exp_err;
	input  [1023:0]	name;	
begin
	data 		= 32'h0000_0000;
	//SETUP PHASE
	@(posedge sys_clk);
	#1;
	tim_psel	= 1'b1;
	tim_pwrite	= 1'b0;
	tim_penable	= 1'b0;
	tim_paddr	= addr;
	tim_pwdata	= 32'h0000_0000;
	tim_pstrb	= 4'b0000;
	
	//ACCESS PHASE
	@(posedge sys_clk);
	#1;
	tim_penable	= 1'b1;
	while(tim_pready !== 1'b1) begin
		@(posedge sys_clk);
		#1;
	end
	
	data = tim_prdata;
	check_pslverr(name,exp_err);

	$display("[APB READ] %0s | time = %0t addr = 0x%03h data = 0x%08h",
		name, $time, addr, data);

	//IDLE 
	@(posedge sys_clk);
	#1;
	apb_idle();

end
endtask
//
task apb_read_check;
	input [11:0] 	addr;
	input [31:0]	expected_data;
	input		exp_err;
	input [1023:0]	name;
	
	reg [31:0] rdata;
begin
	apb_read(addr,rdata,exp_err,name);
	check_equal_32(name,rdata,expected_data);
end
endtask
//==============REPORT==============//
task report_result;
begin
	$display("========================================");
	$display("FINAL TEST REPORT");
	$display("----------------------------------------");
	$display("TOTAL CHECKS	: %0d", total_check);
	$display("PASSED	: %0d", pass_count);
	$display("FAILED	: %0d", fail_count);
	$display("========================================");

	if(fail_count == 0) begin
		$display("Test_result:	PASSED");
	end
	else begin
		$display("Test_result:	FAILED");
	end
end	
endtask	
//
`include "run_test.v"
//===============MAIN===============//
initial begin
	total_check 	= 0;
	fail_count	= 0;
	pass_count	= 0;

	reset_dut;
	
	run_test();
	
	report_result();
	
	#100;
	$finish;
end
endmodule
