task check_gt_32;
	input [1023:0]	name;
	input [31:0] 	actual;
	input [31:0]	min_val;
	begin
		total_check = total_check + 1;

		if(actual > min_val) begin
			pass_count = pass_count + 1;
			$display("[PASS] %0s | actual = 0x%08h > 0x%08h",
				name, actual, min_val);
		end
		else begin
			fail_count = fail_count + 1;
			$display("[FAIL] %0s | actual = 0x%08h > 0x%08h",
				name, actual, min_val);
		end
	end
endtask

task check_lt_32;
	input [1023:0]	name;
	input [31:0] 	actual;
	input [31:0]	max_val;
	begin
		total_check = total_check + 1;

		if(actual < max_val) begin
			pass_count = pass_count + 1;
			$display("[PASS] %0s | actual = 0x%08h > 0x%08h",
				name, actual, max_val);
		end
		else begin
			fail_count = fail_count + 1;
			$display("[FAIL] %0s | actual = 0x%08h > 0x%08h",
				name, actual, max_val);
		end
	end
endtask

task run_test;
	integer div_val;

	reg [31:0] tcr_start;
	reg [31:0] tcr_stop;

	reg [31:0] bypass_cnt;
	reg [31:0] div_cnt;
	reg [31:0] div0_cnt;
	reg [31:0] div2_cnt;
	reg [31:0] div8_cnt;

	reg [31:0] r_low;
	reg [31:0] r_high;
begin
	start_test("cnt_counting_chk");
	//1. TDR pattern load
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0,
		"cnt_counting: timer disable");
	//TDR0
	apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"cnt_counting: TDR0 pattern 0");
	apb_read_check(TDR0_ADDR,32'h0000_0000,1'b0,
		"cnt_counting: TDR0 readback 0");

	apb_write(TDR0_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"cnt_counting: TDR0 pattern F");
	apb_read_check(TDR0_ADDR,32'hFFFF_FFFF,1'b0,
		"cnt_counting: TDR0 readback F");
	
	//TDR1
	apb_write(TDR1_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"cnt_counting: TDR1 pattern 0");
	apb_read_check(TDR1_ADDR,32'h0000_0000,1'b0,
		"cnt_counting: TDR1 readback 0");

	apb_write(TDR1_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"cnt_counting: TDR1 pattern F");
	apb_read_check(TDR1_ADDR,32'hFFFF_FFFF,1'b0,
		"cnt_counting: TDR1 readback F");
	$display("===================================================");
	
	//2. Bypass counting: div_en = 0;
	apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
		"cnt_counting: bypass load TDR0");
	apb_write(TDR0_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"cnt_counting: bypass load TDR1");

	apb_write(TCR_ADDR, 32'h0000_0101, 4'b1111, 1'b0,
		"cnt_counting: timer disable");
	
	repeat(25) @(posedge sys_clk);
	apb_read(TDR0_ADDR, bypass_cnt, 1'b0,
		"cnt_counting: read bypass count");
	
	check_gt_32("cnt_counting: bypass counter increment",
		bypass_cnt, 32'h0000_0000);
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0, 
		"cnt_counting: stop bypass");

	$display("===================================================");
	//3. Divider sweep: div_val 0->8
	div0_cnt = 32'h0000_0000;
	div2_cnt = 32'h0000_0000;
	div8_cnt = 32'h0000_0000;

	for(div_val = 0; div_val <= 8; div_val = div_val + 1) begin
		tcr_start 	= 32'h0000_0003; //timer_en = 1, 
		tcr_start[11:8]	= div_val[3:0]; 

		tcr_stop 	= tcr_start;
		tcr_stop[0]	= 1'b0;

		$display("[INFO] cnt_countng: divider sweep div_val = %0d", div_val);

		apb_write(TDR0_ADDR, 32'h0000_0000, 4'b1111, 1'b0, 
			"cnt_counting: div sweep load TDR0");
		apb_write(TDR1_ADDR, 32'h0000_0000, 4'b1111, 1'b0, 
			"cnt_counting: div sweep load TDR1");
		
		apb_write(TCR_ADDR, tcr_start, 4'b1111, 1'b0,
			"cnt_counting: start divider mode");
		apb_read_check(TCR_ADDR, tcr_start, 1'b0,
			"cnt_counting: TCR divider readback");

		repeat(300) @(posedge sys_clk);

		apb_read(TDR0_ADDR, div_cnt, 1'b0,
			"cnt_counting: read divider count");
		check_gt_32("cnt_counting: divider counter increment",
			div_cnt, 32'h0000_0000);

		if(div_val == 0) begin 
			div0_cnt = div_cnt;
		end
		else if (div_val == 2) begin
		        div2_cnt = div_cnt;
		end
		else if (div_val == 8) begin
			div8_cnt = div_cnt;
		end		
		
		apb_write(TCR_ADDR, tcr_stop,4'b1111, 1'b0,
			"cnt_counting: stop divider_mode");
	
		repeat (2) @(posedge sys_clk);
		apb_write(TCR_ADDR, 32'h0000_0100,4'b1111, 1'b0,
			"cnt_counting: clear");

	$display("===================================================");
	end
	
	//4. divider speed comparison 
	check_gt_32("cnt_counting: div0 faster than div2",
		div0_cnt, div2_cnt);
	check_gt_32("cnt_counting: div2 faster than div8",
		div2_cnt, div8_cnt);
	$display("===================================================");
	
	//5. Overflow 
	apb_write(TDR0_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"cnt_counting: load low near overflow");
	apb_write(TDR1_ADDR, 32'hFFFF_FFFF, 4'b1111, 1'b0,
		"cnt_counting: load high near overflow");
	apb_write(TCR_ADDR, 32'h0000_0101, 4'b1111, 1'b0,
		"cnt_counting: start overflow check");

	repeat(5) @(posedge sys_clk);

	apb_read(TDR1_ADDR, r_high, 1'b0,
		"cnt_counting: read high after overflow");
	apb_read(TDR0_ADDR, r_low, 1'b0,
		"cnt_counting: read low after overflow");
	
	check_equal_32("cnt_counting: high word wrapped to 0",
		r_high, 32'h0000_0000);
	check_lt_32("cnt_counting: low word is small after wrap",
		r_low, 32'h0000_0100);
	
	apb_write(TCR_ADDR, 32'h0000_0100, 4'b1111, 1'b0,
		"cnt_counting: stop overflow check");
		
	end_test("cnt_counting_chk");
end
endtask
