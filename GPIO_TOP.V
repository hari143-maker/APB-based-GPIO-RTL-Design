module gpio_top(input PCLK,PRESET,PWRITE,input [31:0] PADDR,PWDATA,input PSEL,PENABLE,input [31:0]aux_in,input ext_clk_pad_i,output [31:0] PRDATA,inout [31:0] io_pad,output PREADY,IRQ);
wire gpio_inta_o,gpio_we,gpio_eclk;
wire [31:0] gpio_addr,gpio_dat_i,gpio_dat_o,in_pad_i,out_pad_o,oen_padoe_o,aux_i;
wire sys_clk,sys_rst;


apb_slave_interface ASI_DUT(.PCLK(PCLK),.PRESET(PRESET),.PWRITE(PWRITE),.PADDR(PADDR),.PWDATA(PWDATA),.PSEL(PSEL),.PENABLE(PENABLE),.PREADY(PREADY),.gpio_inta_o(gpio_inta_o),.IRQ(IRQ),.PRDATA(PRDATA),.gpio_we(gpio_we),.gpio_addr(gpio_addr),.gpio_dat_i(gpio_dat_i),.gpio_dat_o(gpio_dat_o),.sys_clk(sys_clk),.sys_rst(sys_rst));


gpio_register GR_DUT(.sys_clk(sys_clk),.sys_rst(sys_rst),.gpio_addr(gpio_addr),.gpio_we(gpio_we),.gpio_dat_i(gpio_dat_i),.gpio_dat_o(gpio_dat_o),.gpio_inta_o(gpio_inta_o),
	.in_pad_i(in_pad_i),.out_pad_o(out_pad_o),.oen_padoe_o(oen_padoe_o),.gpio_eclk(gpio_eclk),.aux_i(aux_i));


aux_interface AUX_DUT(.clk(sys_clk),.rst(sys_rst),.aux_in(aux_in),.aux_i(aux_i));



io_interface IO_DUT(.ext_clk_pad_i(ext_clk_pad_i),.out_pad_o(out_pad_o),.oen_padoe_o(oen_padoe_o),.in_pad_i(in_pad_i),.io_pad(io_pad),.gpio_eclk(gpio_eclk));


endmodule
