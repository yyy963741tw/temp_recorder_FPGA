/*
 * I2C Temperature Sensor Controller - I2C 溫度傳感器控制器
 * Function: I2C master controller for temperature sensor reading
 * 功能：用於溫度傳感器讀取的 I2C 主控制器
 *
 * Operation sequence:
 * 1. Write pointer register (0x00)
 * 2. Restart and read 2 bytes (MSB, LSB)
 */
module i2c_temp_sensor (
    input wire rst,                   // Reset signal (active low) - 重置信號（低電平有效）
    input wire osc_int,              // System clock input - 系統時鐘輸入
    input wire start_trigger,        // External trigger signal to start I2C transaction - 啟動I2C傳輸的外部觸發信號
    input wire [7:0] addr_var,       // I2C slave address input - I2C 從設備地址輸入
    input wire [7:0] pointer_reg,    // Pointer register address - 指針寄存器地址
    output wire busy_o,              // Busy status output - 忙碌狀態輸出
    output reg [15:0] temp_data,     // Temperature data output - 溫度數據輸出
    output reg data_ready,           // Data ready flag - 數據準備就緒標誌
    output reg ack_error_o,          // Acknowledge error output - 確認錯誤輸出
    inout wire SDA,                  // I2C Serial Data Line - I2C 串列資料線
    inout wire SCL                   // I2C Serial Clock Line - I2C 串列時鐘線
	,output wire [3:0]Status
	,output reg [3:0]Before_Error_S
	,output reg [9:0]Finish_State
);
assign Status=current_state;
// State machine parameters - 狀態機參數
parameter [4:0] // 狀態機寬度擴展到 5 位元
                // --- 自動初始化狀態 ---
                AUTO_INIT_START     = 5'd0,
                AUTO_INIT_WRITE_CMD = 5'd1,
                AUTO_INIT_WAIT_CMD  = 5'd2,
                AUTO_INIT_WRITE_MSB = 5'd3,
                AUTO_INIT_WAIT_MSB  = 5'd4,
                AUTO_INIT_WRITE_LSB = 5'd5,
                AUTO_INIT_WAIT_LSB  = 5'd6,
                // --- 正常讀取狀態 ---
                IDLE                = 5'd7,   // Idle state
                INIT_DELAY          = 5'd8,
                WRITE_POINTER       = 5'd9,
                WAIT_WRITE          = 5'd10,
                RESTART_DELAY       = 5'd11,
                READ_MSB            = 5'd12,
                WAIT_READ_MSB       = 5'd13,
                READ_LSB            = 5'd14,
                WAIT_READ_LSB       = 5'd15,
                DATA_COMPLETE       = 5'd16,
                ERROR_STATE         = 5'd17;
// Internal signals - 內部信號
reg ena;                         // Enable signal for I2C master - I2C 主控制器啟用信號
wire busy;                       // Busy signal from I2C master - 來自 I2C 主控制器的忙碌信號
reg rw;                          // Read/Write control (0=write, 1=read) - 讀寫控制（0=寫入，1=讀取）
reg [7:0] data_i;                // Data to write to slave - 要寫入從設備的資料
wire [7:0] data_o;               // Data read from slave - 從從設備讀取的資料
wire ack_error;                  // Acknowledge error flag - 確認錯誤標誌

reg [1:0] start_trigger_reg;     // Edge detection registers for the start trigger - 用於啟動觸發的邊緣檢測暫存器
wire start_trigger_fall;         // Falling edge detection for the start trigger - 啟動觸發的下降沿檢測

// Internal clock signals - 內部時鐘信號
wire clk_100K;                   // 100KHz clock signal - 100KHz 時鐘信號

reg [4:0] current_state;         // Current state of state machine
reg initialized;                 // 【新增】初始化完成旗標
reg [19:0] delay_cnt;            // Delay counter - 延遲計數器
reg [7:0] temp_msb, temp_lsb;    // Temporary storage for MSB and LSB - MSB和LSB臨時存儲

// Assignments - 信號指派
assign busy_o = busy;            // Output busy status - 輸出忙碌狀態
assign clk_100K = osc_int;       // Use input clock as 100K clock - 使用輸入時鐘作為100K時鐘

// Start trigger falling edge detection - 啟動觸發下降沿檢測
always @(posedge clk_100K or negedge rst) begin
    if (!rst) begin
        start_trigger_reg <= 2'b00; // Reset edge detection registers - 重置邊緣檢測暫存器
    end else begin
        start_trigger_reg[1] <= start_trigger_reg[0]; // Shift register for edge detection - 用於邊緣檢測的移位暫存器
        start_trigger_reg[0] <= start_trigger;        // Sample input signal - 取樣輸入信號
    end
end

// Falling edge detection logic - 下降沿檢測邏輯
assign start_trigger_fall = (start_trigger_reg == 2'b10) ? 1'b1 : 1'b0;

// Main state machine for temperature sensor reading - 溫度傳感器讀取主狀態機
always @(posedge clk_100K or negedge rst) begin
    if (!rst) begin
        // Reset all signals - 重置所有信號
        current_state <= IDLE; // 重置後直接進入 IDLE
        initialized <= 1'b0;   // 【新增】重置時，將初始化旗標清零
        ena <= 1'b0;
        rw <= 1'b0;
        data_i <= 8'h00;
        delay_cnt <= 0;
        temp_data <= 16'h0000;
        data_ready <= 1'b0;
        ack_error_o <= 1'b0;
        temp_msb <= 8'h00;
        temp_lsb <= 8'h00;
		Before_Error_S <=4'h00;
		Finish_State<=10'h00;
    end else begin
        case (current_state)
            IDLE: begin
				if (start_trigger_fall) begin
                    if (initialized == 1'b0) begin
                        // 如果尚未初始化，則進入初始化流程
                        ena <= 1'b1;
                        rw <= 1'b0; // 寫入模式
                        data_i <= 8'h01; // 設定暫存器位址 (Configuration Register)
                        current_state <= AUTO_INIT_WRITE_CMD;
                    end else begin
                        // 如果已經初始化，則進入正常讀取流程
					    data_ready <= 1'b0; 
					    ack_error_o <= 1'b0;
					    current_state <= INIT_DELAY;
					    delay_cnt <= 0;
                        Finish_State<=10'h01;
                    end
				end
			end
            
            // =================================================================
            //                      自動初始化狀態機部分
            // =================================================================
            AUTO_INIT_WRITE_CMD: begin
                if (busy) current_state <= AUTO_INIT_WAIT_CMD;
            end
            
            AUTO_INIT_WAIT_CMD: begin
                if (!busy) begin
                    ena <= 1'b1; // 保持 ENA
                    data_i <= 8'h0C; // 設定資料 MSB (0x0C20 -> 連續轉換, 無平均, 15.5ms)
                    current_state <= AUTO_INIT_WRITE_MSB;
                end
            end

            AUTO_INIT_WRITE_MSB: begin
                if (busy) current_state <= AUTO_INIT_WAIT_MSB;
            end

            AUTO_INIT_WAIT_MSB: begin
                if (!busy) begin
                    ena <= 1'b1; // 保持 ENA
                    data_i <= 8'h20; // 設定資料 LSB (0x0C20)
                    current_state <= AUTO_INIT_WRITE_LSB;
                end
            end

            AUTO_INIT_WRITE_LSB: begin
                if (busy) current_state <= AUTO_INIT_WAIT_LSB;
            end

            AUTO_INIT_WAIT_LSB: begin
                if (!busy) begin
                    ena <= 1'b0; // 本次寫入完成，拉低 ENA 以產生 STOP
                    initialized <= 1'b1; // 【新增】設定初始化完成旗標
                    current_state <= IDLE; // 初始化完成，回到 IDLE 等待下一次真正的讀取指令
                end
            end
            
            // =================================================================
            //                      正常溫度讀取狀態機部分 (原邏輯)
            // =================================================================
            INIT_DELAY: begin
                if (delay_cnt < 1000) begin
                    delay_cnt <= delay_cnt + 1;
                end else begin
                    current_state <= WRITE_POINTER;
                    delay_cnt <= 0;
                    ena <= 1'b1;
                    rw <= 1'b0;
                    data_i <= pointer_reg;
					Finish_State<=10'h03;
				end
            end
            
            WRITE_POINTER: begin
                if (busy) begin
                     current_state <= WAIT_WRITE;
					Finish_State<=10'h07;
                end
            end
            
            WAIT_WRITE: begin
                if (!busy) begin
                    if (ack_error) begin
                        current_state <= ERROR_STATE;
                        Before_Error_S <= WAIT_WRITE;
                        ack_error_o <= 1'b1;
                        ena <= 1'b0;
                    end else begin
                        current_state <= RESTART_DELAY;
                        delay_cnt <= 0;
                        ena <= 1'b0;
						Finish_State<=Finish_State|10'h8;
                    end
                end
            end
            
            RESTART_DELAY: begin
                // if (delay_cnt < 20'd34000) begin // (約 16.3ms @ 2.08MHz)
                if (delay_cnt < 20'd100) begin // (約 16.3ms @ 2.08MHz)
					delay_cnt <= delay_cnt + 1;
                end else begin
                    current_state <= READ_MSB;
                    delay_cnt <= 0;
                    ena <= 1'b1;
                    rw <= 1'b1;
					Finish_State<=Finish_State|10'h10;
                end
            end
            
            READ_MSB: begin
                if (busy) begin
                    current_state <= WAIT_READ_MSB;
                    Finish_State<=Finish_State|10'h20;
                end
            end
            
            WAIT_READ_MSB: begin
                if (!busy) begin
                    if (ack_error) begin
                        current_state <= ERROR_STATE;
                        Before_Error_S <= WAIT_READ_MSB;
                        ack_error_o <= 1'b1;
                        ena <= 1'b0;
                    end else begin
                        temp_msb <= data_o;
                        current_state <= READ_LSB;
						Finish_State<=Finish_State|10'h40;
                    end
                end
            end
            
            READ_LSB: begin
                if (busy) begin
                    current_state <= WAIT_READ_LSB;
                    Finish_State<=Finish_State|10'h80;
                end
            end
            
            WAIT_READ_LSB: begin
                if (!busy) begin
                    if (ack_error) begin
                        current_state <= ERROR_STATE;
                        Before_Error_S <= WAIT_READ_LSB;						
                        ack_error_o <= 1'b1;
                    end else begin
                        temp_lsb <= data_o;
                        current_state <= DATA_COMPLETE;
                        Finish_State<=Finish_State|10'h100;
                    end
                    ena <= 1'b0;
                end
            end
            
            DATA_COMPLETE: begin
                temp_data <= {temp_lsb, temp_msb}; 
                data_ready <= 1'b1;
                current_state <= IDLE;
				Finish_State<=Finish_State|10'h200;
            end
            
            ERROR_STATE: begin
                ena <= 1'b0;
                if (start_trigger_fall) begin
                    current_state <= IDLE;
                    ack_error_o <= 1'b0;
                end
            end
            
            default: begin
                current_state <= IDLE;
            end
        endcase
    end
end

// I2C Master instantiation - I2C 主控制器例化
i2c_master 
#(
     .input_clk(2080000) ,
	 .bus_clk(20000)          // 【核心修正】將 I2C 速度設定為穩定的 100kHz

) 
I2C_Master_Temp (
    .clk(osc_int),                 // System clock input - 系統時鐘輸入
    .reset_n(rst),                 // Reset signal (active low) - 重置信號（低電平有效）
    .addr(addr_var[6:0]),          // 7-bit slave address - 7位元從設備地址
    .ena(ena),                     // Enable transaction - 啟用傳輸
    .rw(rw),                       // Read/Write control - 讀寫控制
    .data_wr(data_i),              // Data to write - 要寫入的資料
    .busy(busy),                   // Busy status - 忙碌狀態
    .data_rd(data_o),              // Data read from slave - 從從設備讀取的資料
    .ack_error(ack_error),         // Acknowledge error - 確認錯誤
    .sda(SDA),                     // Serial Data Line - 串列資料線
    .scl(SCL)                      // Serial Clock Line - 串列時鐘線
);
endmodule