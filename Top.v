module Top_V (
    // 系統時鐘和重置
    input  wire rst,
    
    // I2C 匯流排信號 (16組)
    inout  wire [15:0] SDA,
    inout  wire [15:0] SCL,
    
	//ALT
    input  wire [15:0]ALT,

    // I2C 狀態輸出
    // output wire [15:0] busy_o,
    
    // SPI 介面信號
    input  wire MOSI,
    output wire MISO,
    input  wire SCLK,
    input  wire CS    
    // SPI 控制和狀態信號
	// ,output wire [9:0]test_output
  
);

defparam OSCH_INT.NOM_FREQ="2.08";
OSCH OSCH_INT
(
	.STDBY(1'b0),
	.OSC(osc_int),
	.SEDSTDBY()
);
wire clk_2MHZ=osc_int;

wire [15:0]IIC_START;

// SPI 模組實例化
SPI  SPI1 (
    .clk_2MHZ(clk_2MHZ),
    .MOSI(MOSI),
    .MISO(MISO),
    .SCLK(SCLK),
    .CS(CS),
	.IIC_START(IIC_START),
	
	.iic_addresses_out(addr_0_15),
	
	.busy_o(busy_o_for_spi),
    .temp_data(temp_data_for_spi), 
    .data_ready(data_ready_for_spi),
    .ack_error_o(ack_error_o_for_spi),  
	
	.ALT(ALT),	
    .rst(rst)
	,.test(test)
);
wire [15:0]test;
// assign test={8'hAA,Before_Error_S[63:60],Status[63:60]};
assign test={6'h2F,Finish_State[159:150]};

wire [7:0] addr_var0 = 8'h48; // ADD0 接 GND
wire [7:0] addr_var1 = 8'h49; // ADD0 接 V+
wire [7:0] addr_var2 = 8'h4A; // ADD0 接 SDA
wire [7:0] addr_var3 = 8'h4B; // ADD0 接 SCL

wire [127:0] addr_0_15 ; 
       
wire [255:0] temp_data_from_i2c;      // 用於從 16 個 I2C 模組接收資料
reg  [255:0] temp_data_for_spi;       // 用於提供穩定的資料給 SPI 模組
wire [15:0] busy_o, data_ready, ack_error_o;
reg  [15:0] busy_o_for_spi, data_ready_for_spi, ack_error_o_for_spi; 

wire [63:0] Status;
wire [63:0] Before_Error_S;
wire  [159:0] Finish_State;

// I2C 模組實例化 - 使用 generate 語法
genvar i;
generate
    for (i = 0; i < 16; i = i + 1) begin : i2c_gen
        i2c_temp_sensor i2c_inst (
            .rst(rst),
            .osc_int (osc_int),
            .start_trigger (IIC_START[i]),
			// .addr_var    (addr_var0),
			.addr_var    (addr_0_15[(i*8+7):i*8]),          
			
			.pointer_reg (0),  
            .busy_o      (busy_o[i]),			
            .temp_data   (temp_data_from_i2c[(i*16+15):i*16]), 
			.data_ready  (data_ready[i]),
			.ack_error_o (ack_error_o[i]),
            .SDA         (SDA[i]),
            .SCL         (SCL[i])
			,.Status(Status[(i*4+3):i*4])
			,.Before_Error_S(Before_Error_S[(i*4+3):i*4])
			,.Finish_State(Finish_State[(i*10+9):i*10])
        );
    end
endgenerate

always @(posedge osc_int or negedge rst) begin
    if (!rst) begin
        temp_data_for_spi   <= 256'b0;
        busy_o_for_spi      <= 16'b0;
        data_ready_for_spi  <= 16'b0;
        ack_error_o_for_spi <= 16'b0;
    end else begin
	    busy_o_for_spi      <= busy_o;
        data_ready_for_spi  <= data_ready;
        ack_error_o_for_spi <= ack_error_o;
        // --- 手動展開迴圈 (Manually unrolled loop) ---
        if (data_ready[0])  temp_data_for_spi[15:0]   <= temp_data_from_i2c[15:0];
        if (data_ready[1])  temp_data_for_spi[31:16]  <= temp_data_from_i2c[31:16];
        if (data_ready[2])  temp_data_for_spi[47:32]  <= temp_data_from_i2c[47:32];
        if (data_ready[3])  temp_data_for_spi[63:48]  <= temp_data_from_i2c[63:48];
        if (data_ready[4])  temp_data_for_spi[79:64]  <= temp_data_from_i2c[79:64];
        if (data_ready[5])  temp_data_for_spi[95:80]  <= temp_data_from_i2c[95:80];
        if (data_ready[6])  temp_data_for_spi[111:96] <= temp_data_from_i2c[111:96];
        if (data_ready[7])  temp_data_for_spi[127:112]<= temp_data_from_i2c[127:112];
        if (data_ready[8])  temp_data_for_spi[143:128]<= temp_data_from_i2c[143:128];
        if (data_ready[9])  temp_data_for_spi[159:144]<= temp_data_from_i2c[159:144];
        if (data_ready[10]) temp_data_for_spi[175:160]<= temp_data_from_i2c[175:160];
        if (data_ready[11]) temp_data_for_spi[191:176]<= temp_data_from_i2c[191:176];
        if (data_ready[12]) temp_data_for_spi[207:192]<= temp_data_from_i2c[207:192];
        if (data_ready[13]) temp_data_for_spi[223:208]<= temp_data_from_i2c[223:208];
        if (data_ready[14]) temp_data_for_spi[239:224]<= temp_data_from_i2c[239:224];
        if (data_ready[15]) temp_data_for_spi[255:240]<= temp_data_from_i2c[255:240];
    end
end



endmodule