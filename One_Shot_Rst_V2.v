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
module One_Shot_Rst_V2
#(parameter cnt_max = 7,
  parameter cnt_bit = 3 
)
(
    // --- 原有介面 ---
    input [15:0] control,
    input [15:0] instruction,
    input clk,
    input rst,                  // 假設為高電位有效的同步重置
    output OneShotRst,          // 輸出脈衝 (同原設計)

    // --- 新增介面 ---
    input [15:0] data_in,       // 新增的16位元輸入
    output [15:0] data_out // 新增的反向值輸出
);

//================================================================
// 1. 維持原架構：產生一個長度為 cnt_max 的脈衝 (OneShotRst)
//================================================================
reg [cnt_bit-1:0] cnt;
reg [cnt_bit-1:0] cnt_ns;

assign OneShotRst = (control == instruction) & (cnt < cnt_max);

// 計數器次態邏輯
always @(*) begin
    if (control == instruction) begin
        if (cnt < cnt_max) begin
            cnt_ns = cnt + 1; // 條件滿足且計數未滿時，計數器遞增
        end else begin
            cnt_ns = cnt;     // 計數已滿，停止計數
        end
    end else begin
        cnt_ns = 0;           // 條件不滿足時，計數器歸零
    end
end

always @(posedge clk) begin
    if (rst)
        cnt <= cnt_ns;
    else
        cnt <= 0;
end

//================================================================
// 2. 新增功能：在脈衝期間，輸出反向的16位元值
//================================================================
// 使用 assign 陳述式，建立一個組合邏輯輸出
// - 當 OneShotRst 為 1 (脈衝期間)，輸出 data_in 
// - 當 OneShotRst 為 0 (非脈衝期間)，輸出 0
assign data_out = OneShotRst ? data_in : 16'h0000;

endmodule
