function [31:0] apply_strb;
	input [31:0] old_data;
	input [31:0] wr_data;
	input [3:0]  strb;
begin
	apply_strb = old_data;
	
	if(strb[0]) apply_strb[7:0] = wr_data[7:0];
	if(strb[1]) apply_strb[15:8] = wr_data[15:8];
	if(strb[2]) apply_strb[23:16] = wr_data[23:16];
	if(strb[3]) apply_strb[31:24] = wr_data[31:24];
end
endfunction
task run_test;
	integer i;
	reg [3:0]  strb;
        reg [31:0] base_data;
	reg [31:0] wr_data;
	reg [31:0] expected;	
begin
	start_test("reg_byte_access");
	//1. TCMP0 sweep	
	base_data = 32'h1122_3344;
	wr_data   = 32'hAABB_CC_DD;

	for(i = 0; i < 16; i = i + 1) begin
		strb 		= i[3:0];
		expected 	= apply_strb(base_data, wr_data, strb);

		apb_write(TCMP0_ADDR, base_data, 4'b1111, 1'b0,
			"byte_access: TCMP0 set base");
		apb_write(TCMP0_ADDR, wr_data, strb, 1'b0,
			"byte_access: TCMP0 partial write");
		apb_read_check(TCMP0_ADDR, expected, 1'b0,
			"byte_access: TCMP0 masked readback");
	end
	$display("==================================================================");
	//2. TCR partial write
	apb_write(TCR_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
	       	"byte_access: TCR default value");	
	
	apb_write(TCR_ADDR, 32'hFFFF_F802, 4'b0011, 1'b0,
		"byte_access: partial write TCR");
	apb_read_check(TCR_ADDR, 32'h0000_0802, 1'b0, 
		"byte_access: partial readback TCR");
	$display("==================================================================");
	//3. TIER partial write
	apb_write(TIER_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
	       	"byte_access: TIER default value");	
	
	apb_write(TIER_ADDR, 32'hFFFF_FFFF, 4'b0001, 1'b0,
		"byte_access: partial byte0 write TIER");
	apb_read_check(TIER_ADDR, 32'h0000_0001, 1'b0, 
		"byte_access: bit0 readback TIER");
	$display("==================================================================");
	//4. THCSR partial write
	apb_write(THCSR_ADDR, 32'h0000_0000, 4'b1111, 1'b0,
	       	"byte_access: TIER default value");	
	
	apb_write(THCSR_ADDR, 32'hFFFF_FFFF, 4'b0001, 1'b0,
		"byte_access: partial byte0 write THCSR");
	apb_read_check(THCSR_ADDR, 32'h0000_0001, 1'b0, 
		"byte_access: THCSR halt_req readback");
	end_test("reg_byte_access");
end
endtask
