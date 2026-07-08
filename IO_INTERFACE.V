//IO INTERFACE MODULE

module io_interface(input ext_clk_pad_i,
		    input [31:0] out_pad_o,oen_padoe_o,
		    output [31:0] in_pad_i,
		    inout [31:0]io_pad,
		    output gpio_eclk);
//we are making in_pad_i is equal to io_pad
assign in_pad_i = io_pad;
assign gpio_eclk = ext_clk_pad_i;

genvar i;
 generate 
	 for(i=0;i<=31;i=i+1)
	 begin :io_inf
		 assign io_pad[i] = oen_padoe_o[i]? out_pad_o[i]:1'bz;
	 end
 endgenerate

 
 endmodule 
