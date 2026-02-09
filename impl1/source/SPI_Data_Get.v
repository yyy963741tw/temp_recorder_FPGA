module SPI_Data_Get(
input clk,
input CS,
input [15:0]CMD,
input [15:0]DataIn,
input rst,	//active Low
input  [15:0]CMDValue,
input  [15:0]DefaultValue,
output reg [15:0]DataOut

);

reg [15:0]DataOut_ns;

always@(posedge clk)begin
	if (!rst)	
		DataOut 	=DefaultValue;//16'h0;
	else
		DataOut=DataOut_ns;
	end	
	
always@(*)begin
    if (CS&(CMD==CMDValue))
		DataOut_ns=DataIn;
	else	
		DataOut_ns=DataOut;
	end		
	
	
	
	
endmodule 