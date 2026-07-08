// GPIO_REGISTER MODULE
`define GPIO_RGPIO_IN    32'h00 //address 0x00
`define GPIO_RGPIO_OUT   32'h04 //address 0x04
`define GPIO_RGPIO_OE    32'h08 //address 0x08
`define GPIO_RGPIO_INTE  32'h0c //address 0x0c
`define GPIO_RGPIO_PTRIG 32'h10 //address 0x10
`define GPIO_RGPIO_AUX   32'h14 //address 0x14
`define GPIO_RGPIO_CTRL  32'h18 //address 0x18
`define GPIO_RGPIO_INTS  32'h1c //address 0x1c
`define GPIO_RGPIO_ECLK  32'h20 //address 0x20
`define GPIO_RGPIO_NEC   32'h24 //address 0x24
`define GPIO_RGPIO_CTRL_INTE 0
`define GPIO_RGPIO_CTRL_INTS 1


module gpio_register(input sys_clk,input sys_rst,input [31:0]gpio_addr,input gpio_we,input [31:0]gpio_dat_i,output reg [31:0]gpio_dat_o,output gpio_inta_o,
	input [31:0] in_pad_i,output [31:0] out_pad_o,output [31:0] oen_padoe_o,input gpio_eclk,input [31:0]aux_i);

reg [31:0] rgpio_in;//Rgpio_in register
reg [31:0] rgpio_out;//rgpio_out reg
reg [31:0] rgpio_oe;//rgpio_oe reg
reg [31:0] rgpio_inte;
reg [31:0] rgpio_ptrig;
reg [31:0] rgpio_aux;
reg [1:0] rgpio_ctrl;
reg [31:0] rgpio_ints;
reg [31:0] rgpio_eclk;
//gpio active neg edge register 
reg [31:0] rgpio_nec;
reg [31:0] dat_reg;

wire [31:0]exct_in;//muxed inputs sampled bby external clock
reg [31:0] pextc_sampled; //posedge external clock sampled inputs
reg [31:0] nextc_sampled; //negedge external clock sampled inputs

//1 write to RGPIO_CTRL or update of RGPIO_CTRL[INT] bit

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_ctrl <= 2'b0;
	else if((gpio_addr == `GPIO_RGPIO_CTRL) && gpio_we)
		rgpio_ctrl <= gpio_dat_i[1:0];
	else if(rgpio_ctrl[`GPIO_RGPIO_CTRL_INTE])
		rgpio_ctrl[`GPIO_RGPIO_CTRL_INTS] <= rgpio_ctrl[`GPIO_RGPIO_CTRL_INTS]| gpio_inta_o;
end

//2 RGPIO_OUT

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_out <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_OUT) && gpio_we)
		rgpio_out <= gpio_dat_i[31:0];
	else 
		rgpio_out <= rgpio_out;
end

//3 RGPIO_OE

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_oe <=32'b0;
	else if((gpio_addr == `GPIO_RGPIO_OE) && gpio_we)
		rgpio_oe <= gpio_dat_i[31:0];
end

//4 RGPIO_INTE

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_inte <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_INTE) && gpio_we)
		rgpio_inte <= gpio_dat_i[31:0];
end

//5 RGPIO_PTRIG

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_ptrig <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_PTRIG) && gpio_we)
		rgpio_ptrig <= gpio_dat_i[31:0];
end

//6 RGPIO_AUX	
always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_aux <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_AUX) && gpio_we)
		rgpio_aux <= gpio_dat_i[31:0];
end

//7 RGPIO_ECLK
always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_eclk <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_ECLK) && gpio_we)
		rgpio_eclk <= gpio_dat_i[31:0];
end

//8 RGPIO_NEC

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_nec <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_NEC) && gpio_we)
		rgpio_nec <= gpio_dat_i[31:0];
end

//9 latch onto RGPIO_IN
wire [31:0] in_muxed;
always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_in <= 32'b0;
	else 
		rgpio_in <= in_muxed;
end

assign in_muxed = (rgpio_eclk & exct_in) || (~rgpio_eclk & in_pad_i);
assign extc_in = (~rgpio_nec & pextc_sampled) || (rgpio_nec & nextc_sampled);

//posedge externalclock sampled inputs

always @(posedge gpio_eclk or posedge sys_rst)
begin
	if(sys_rst)
		pextc_sampled <= 32'b0;
	else
		pextc_sampled <= in_pad_i;
end

//negedge externalclock sampled inputs

always @(negedge gpio_eclk or posedge sys_rst)
begin
	if(sys_rst)
		nextc_sampled <= 32'b0;
	else
		nextc_sampled <= in_pad_i;
end


// mux all registers when doing a read of gpio registers

always @(*)
begin
	case(gpio_addr)
		`GPIO_RGPIO_IN :begin
		     	  	dat_reg = rgpio_in;
				end
		`GPIO_RGPIO_OUT :begin
		     	  	dat_reg = rgpio_out;
				end

		`GPIO_RGPIO_OE :begin
		     	  	dat_reg = rgpio_oe;
				end
   
		`GPIO_RGPIO_INTE :begin
		     	  	dat_reg = rgpio_inte;
				end
 
		`GPIO_RGPIO_PTRIG :begin
		     	  	dat_reg = rgpio_ptrig;
				end
 
		`GPIO_RGPIO_AUX   :begin
		     	  	dat_reg = rgpio_aux;
				end

		`GPIO_RGPIO_CTRL :begin
		     	  	dat_reg[1:0]= rgpio_ctrl;
				dat_reg[31:2] = 30'b0;
				end
 
		`GPIO_RGPIO_INTS :begin
		     	  	dat_reg = rgpio_ints;
				end
 
		`GPIO_RGPIO_ECLK  :begin
		     	  	dat_reg = rgpio_eclk;
				end

		`GPIO_RGPIO_NEC  :begin
		     	  	dat_reg = rgpio_nec;
				end

			default:dat_reg = rgpio_in;
		endcase
	end
//gpio_data_output 

always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		gpio_dat_o <= 32'b0;
	/*else if(gpio_we == 0)
		gpio_dat_o <= dat_reg; */
	else
		gpio_dat_o <= dat_reg;
end

//10 RGPIO_INTS WRITE AND READ REGISTER
always @(posedge sys_clk or posedge sys_rst)
begin
	if(sys_rst)
		rgpio_ints <= 32'b0;
	else if((gpio_addr == `GPIO_RGPIO_INTS) && gpio_we)
		rgpio_ints <= gpio_dat_i;
	else if(rgpio_ctrl[`GPIO_RGPIO_CTRL_INTS])
		rgpio_ints <= (rgpio_ints |((in_muxed ^ rgpio_in) & ~(in_muxed ^ rgpio_ptrig)) & rgpio_inte);
end

//generate interrupt request
assign gpio_inta_o = |rgpio_ints ? rgpio_ctrl[`GPIO_RGPIO_CTRL_INTE]:1'b0;
//output enable are RGPIO_OE bits
assign oen_padoe_o = rgpio_oe;
//generate gpio outputs
assign out_pad_o = (rgpio_out & ~rgpio_aux) | (aux_i & rgpio_aux);

endmodule
