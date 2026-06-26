task check_gt_32;
	input [1023:0] 	name;
	input [31:0]   	actual;
	input [31:0]	min_value;
begin
	total_check = total_check + 1;
	
	if(actual > min_value) begin
		pass_count = pass_count + 1;
		$display("[PASS] %0s | actual = 0x%08h > 0x%08h",
			name, actual, min_value);
	end
	else begin
		fail_count = fail_count + 1;
		$display("[fail] %0s | actual = 0x%08h > 0x%08h",
		name, actual, min_value);
	end
end
endtask

task run_test;
	reg [31:0] cnt_before_halt;
	reg [31:0] cnt_halt_1;
	reg [31:0] cnt_halt_2;
	reg [31:0] cnt_after_resume;
	reg [31:0] cnt_dbg0_1;
	reg [31:0] cnt_dbg0_2;
	begin
	start_test("cnt_halt_chk");
	
	//1. dbg_mode = 1, timer running
	dbg_mode = 1'b1;

	apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: load TDR0");
	apb_write(TDR1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: load TDR1");
	apb_write(TCR_ADDR, 32'h0000_0101, 4'b1111, 1'b0,
		"halt: start timer");

	repeat (5) @(posedge sys_clk);
	apb_read(TDR0_ADDR, cnt_before_halt, 1'b0,
		"halt: read counter before halt");
	check_gt_32("halt: counter running before halt",
		cnt_before_halt, 32'h0000_0000);
	$display("=========================================================");

	//2. Enter halt
	apb_write(THCSR_ADDR, 32'h0000_0001, 4'b1111, 1'b0,
	       "halt: request halt");
	repeat (2) @(posedge sys_clk);
	apb_read_check(THCSR_ADDR, 32'h0000_0003, 1'b0,
		"halt: halt_ack and halt_req set");
	apb_read(TDR0_ADDR, cnt_halt_1, 1'b0,
		"halt: read counter at halt");

	repeat (5) @(posedge sys_clk);
	apb_read(TDR0_ADDR, cnt_halt_2, 1'b0,
		"halt: read counter while halted");

	check_equal_32("halt: counter holds while halted",
		cnt_halt_2, cnt_halt_1);
	$display("===========================================================");
	
	//3. Release halt
	apb_write(THCSR_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: release halt");
	
	repeat (2) @(posedge sys_clk);
	
	apb_read_check(THCSR_ADDR, 32'h0000_0000, 1'b0,
		"halt: halt released");

	repeat (5) @(posedge sys_clk);

	apb_read(TDR0_ADDR, cnt_after_resume, 1'b0, 
		"halt: read counter after resume");
	check_gt_32("halt: counter resumes after halt release", 
		cnt_after_resume, cnt_halt_2);
		
	$display("=============================================================");

	//4. dbg_mode = 0, halt_req should not halt counter
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0,
		"halt: disable timer and clear counter");
	
	dbg_mode = 1'b0;

	apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: reload TDR0");
	apb_write(TDR1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: reload TDR1");
	apb_write(TCR_ADDR, 32'h0000_0101, 4'b1111, 1'b0, 
		"halt: restart timer dbg0");

	repeat (3) @(posedge sys_clk);
	
	apb_write(THCSR_ADDR, 32'h0000_0001, 4'b1111, 1'b0,
		"halt: halt_req with dbg_mode0");
	apb_read_check(THCSR_ADDR, 32'h0000_0001, 1'b0, 
		"halt: halt_ack stays 0 when dbg_mode0");
	
	apb_read(TDR0_ADDR, cnt_dbg0_1, 1'b0,
		"halt: read counter dbg0 first");
	repeat (5) @(posedge sys_clk);

	apb_read(TDR0_ADDR, cnt_dbg0_2, 1'b0,
		"halt: read counter dbg0 second");

	check_gt_32("halt: counter still runs when dbg_mode0",
		cnt_dbg0_2, cnt_dbg0_1);
	$display("=============================================================");
	//6. Halt in divider mode 
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0,
		"halt: stop previous timer");
	
	repeat (2) @(posedge sys_clk);
	
	apb_write(THCSR_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: clear halt_request");
	
	dbg_mode = 1'b1;
	
	apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: reload TDR0");
	apb_write(TDR1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"halt: reload TDR1");
	apb_write(TCR_ADDR, 32'h0000_0203, 4'b1111, 1'b0,
		"halt: start timer in divider mode");
	
	repeat (10) @(posedge sys_clk);

	apb_write(THCSR_ADDR, 32'h0000_0001, 4'b1111, 1'b0,
		"halt: request halt in divider mode");
	apb_read_check(THCSR_ADDR, 32'h0000_0003, 1'b0,
		"halt: halt_ack and halt_req readback");
	
	apb_read(TDR0_ADDR, cnt_halt_1, 1'b0,
		"halt: read counter first while halted");
	
	repeat (5) @(posedge sys_clk);
	apb_read(TDR0_ADDR, cnt_halt_2, 1'b0,
		"halt: read counter second while halted");

	check_equal_32("halt: counter holds in divider mode",
		cnt_halt_1, cnt_halt_2);
	end_test("cnt_halt_chk");
	end
endtask
