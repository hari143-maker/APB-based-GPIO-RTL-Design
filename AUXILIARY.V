//auxiliary interface module
module aux_interface(input clk,rst,
		     input [31:0]aux_in,
		     output reg [31:0] aux_i);
//to store the auxiliary inputs

always@(posedge clk or posedge rst)
begin
	if(rst)
		aux_i <= 32'b0;
	else
		aux_i <= aux_in;
end
endmodule
