`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2021/12/02 09:45:12
// Design Name: 
// Module Name: One_Shot_Rst
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module One_Shot_Rst
#(parameter  cnt_max =7 ,
  parameter  cnt_bit =3 
)
(
input [15:0]control,
input [15:0]instruction,
input clk,
input rst,
output reg OneShotRst
    );
	reg OneShotRst_ns;
	always@(*)
		OneShotRst_ns=rst?OneShotRst:0;
	always@(posedge clk)
		OneShotRst=(control==instruction)&(cnt<cnt_max)	?	1	:	0;//OneShotRst_ns;
		
	reg [cnt_bit-1:0]cnt,cnt_ns;	
	always@(*)
		cnt_ns=		(control==instruction)?		(OneShotRst&cnt<cnt_max? cnt+1:cnt):		0;
	always@(posedge clk)
		cnt=rst?cnt_ns:0;//OneShotRst start count;	
	
	
endmodule
