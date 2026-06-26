task run_test;
	integer div_val;
	reg [31:0] wr_data;
begin
	start_test("apb_pslverr_chk");
	//1. Set legal TCR base
	apb_write(TCR_ADDR, 32'h0000_0202, 4'b1111, 1'b0,
		"pslverr: legal TCR base");
	apb_read_check(TCR_ADDR, 32'h0000_0202, 1'b0,
		"pslverr: legal TCR base readback");
	$display("======================================================");

	//2. Invalid div_val while timer disable
	for( div_val = 9; div_val <= 15; div_val = div_val + 1) begin
		wr_data = 32'h0000_0002;
		wr_data[11:8] = div_val [3:0];

		apb_write(TCR_ADDR, wr_data, 4'b1111, 1'b1,
			"pslverr: illegal div_val write");
		apb_read_check(TCR_ADDR, 32'h0000_0202, 1'b0,
			"pslverr: TCR unchanged after illegal div_val");
	end
	$display("======================================================");

	//3. Start timer with legal divider config
	apb_write(TCR_ADDR, 32'h0000_0203, 4'b1111, 1'b0,
	       "pslverr: start timer legal divider");
	apb_read_check(TCR_ADDR, 32'h0000_0203, 1'b0,
	 	"pslverr: running timer TCR readback");
	$display("======================================================");
	
	//4. Protected write: change div_val while timer is running
	apb_write(TCR_ADDR, 32'h0000_0303, 4'b1111, 1'b1,
		"pslverr: change div_val while running");
	apb_read_check(TCR_ADDR, 32'h0000_0203, 1'b0,
		"pslverr: TCR unchanged after div_val change");
	$display("======================================================");
	
	//5. Protected write: change div_en while timer is running
	apb_write(TCR_ADDR, 32'h0000_0201, 4'b1111, 1'b1, 
		"pslverr: change div_en while running");
	apb_read_check(TCR_ADDR, 32'h0000_0203, 1'b0,
		"pslverr: TCR unchanged after div_en change");
	$display("======================================================");

	//6. legal disable timer: timer_en changes 1-> 0
	apb_write(TCR_ADDR, 32'h0000_0202, 4'b1111, 1'b0, 
		"pslverr: disable timer legal");
	apb_read_check(TCR_ADDR, 32'h0000_0202, 1'b0,
		"pslverr: TCR after legal disable");
	end_test("apb_pslverr_chk");	
end
endtask
