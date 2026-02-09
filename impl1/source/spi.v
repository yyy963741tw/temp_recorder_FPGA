module SPI
#(parameter CH_CNT=4,
parameter V_CNT=2
)
(
clk_2MHZ,
MOSI,
MISO,
SCLK,
CS,

IIC_START,
busy_o,
temp_data,
ALT,

data_ready,
ack_error_o,
  
iic_addresses_out ,


rst
,test
);
output [15:0]IIC_START;
input [15:0]test;
output wire [127:0] iic_addresses_out ;

input  wire [15:0]ALT;

input wire [15:0] busy_o,data_ready,ack_error_o;
input wire [255:0] temp_data;

input clk_2MHZ;

input 	MOSI;
output	MISO;
input 	SCLK;
input	CS;

input 	rst;

assign MISO=CS?1'bz:data_out[31];

reg [31:0]data_in,data_out;
reg [31:0]data_in_ns,data_out_ns;
reg [31:0]data_in_last;

wire [15:0] CMD,Data;
assign CMD	= 	data_in[31:16];
assign Data	=	data_in[15:0];
reg		[2:0]SCLKr;
reg		[2:0]CSr;
reg		[1:0]MOSIr;
reg		[2:0]CS_FALLr;

always@(posedge clk_2MHZ)begin
	if(!rst)begin
		SCLKr	<= 3'b000;
		CSr		<= 3'b000;
		CS_FALLr<= 3'b000;
		MOSIr	<= 2'b00;
	end else begin
		SCLKr	<= {SCLKr[1:0],SCLK};
		CSr		<= {CSr[1:0],CS};
		CS_FALLr<= {CS_FALLr[1:0],CS_fall};
		MOSIr	<= {MOSIr[0],MOSI};
	end
end


wire SCLK_rise		;
wire SCLK_fall		;
wire CS_rise		;
wire CS_fall		;
wire CS_FALLr_rise  ;
wire CS_low		    ;
wire MOSI_data	    ;



assign	SCLK_rise	= (SCLKr[2:1] == 2'b01)?1'b1:1'b0;
assign	SCLK_fall	= (SCLKr[2:1] == 2'b10)?1'b1:1'b0;
assign	CS_rise		= (CSr[2:1] == 2'b01)?1'b1:1'b0;
assign	CS_fall		= (CSr[2:1] == 2'b10)?1'b1:1'b0;
assign	CS_FALLr_rise= (CS_FALLr[2:1] == 2'b01)?1'b1:1'b0;	
assign	CS_low		= !CSr[1];
assign	MOSI_data	= MOSIr[1];

always@(*)	begin
	if(SCLK_rise && CS_low)begin
		data_in_ns={data_in[30:0],MOSI_data};
	end else begin
		data_in_ns=data_in;
	end
end
always@(posedge clk_2MHZ) begin
	data_in=!rst?32'd0:data_in_ns;
	end	


// always@(negedge clk_2MHZ)
	// if(CS_FALLr_rise) data_in_last <= data_in;
	
	

wire [31:0]Version_Number=32'h31393931;//add Version_Number
// wire [31:0]Version_Number=32'h54455345;//add Version_Number


wire [31:0]CheckSum=32'hA5A55A5A;

always@(*)	begin 
if(CS_fall) begin	
	if({CMD,Data}==32'h00ff0001)	
		data_out_ns	<=	{15'h0,busy_o};
	else if	({CMD,Data}==32'h00ff0002)		
		data_out_ns	<=	{15'h0,data_ready};
	else if	({CMD,Data}==32'h00ff0003)		
		data_out_ns	<=	{15'h0,ack_error_o};	
	else if	({CMD,Data}==32'h00ff0004)		
		data_out_ns	<=	Version_Number;		
	else if	({CMD,Data}==32'h00ff0005)		// 新增：temp_data傳輸
		data_out_ns	<=	temp_data[31:0];
	else if	({CMD,Data}==32'h00ff0006)		
		data_out_ns	<=	{15'h0,ALT};
	else if	({CMD,Data}==32'h00ff0007)		
		data_out_ns	<=	{15'h0,test};	
	else if	({CMD,Data}==32'h00ff0008)	
		// data_out_ns <= 32'hAAAA5555; // *** 暫時修改 ***
		// data_out_ns <= {31'b0, data_ready[15]}; // *** 暫時修改 ***
		data_out_ns	<=	{15'h0,temp_data[255:240]};//temp_data[255:224];	
	else if (CMD == 16'h00FF && Data >= 16'h0040 && Data <= 16'h004F)
		data_out_ns <= {16'h0, temp_data[ (Data[3:0] * 16) + 15 -: 16 ] };	
	else if	({CMD,Data}==32'h00ff0019)		
		data_out_ns	<=	CheckSum;	
	else if	({CMD,Data}==32'h00ff00ff)	//Try
		data_out_ns	<=	data_in_last;	
	else 
		data_out_ns	<=32'ha5a5a5a5;
end else if(SCLK_rise && CS_low) begin
        if(temp_data_mode) begin
            // 在temp_data模式下的處理
            if(temp_data_bit_count == 5'd31) begin
                // 當前段的最後一個bit，需要準備下一段
                // 但temp_data_index還沒更新，所以我們需要預先計算下一段
                case(temp_data_index)
                    3'd0: data_out_ns <= temp_data[63:32]   ; // 載入第2段
                    3'd1: data_out_ns <= temp_data[95:64]   ; // 載入第3段
                    3'd2: data_out_ns <= temp_data[127:96]  ; // 載入第4段
                    3'd3: data_out_ns <= temp_data[159:128] ; // 載入第5段
                    3'd4: data_out_ns <= temp_data[191:160] ; // 載入第6段
                    3'd5: data_out_ns <= temp_data[223:192] ; // 載入第7段
                    3'd6: data_out_ns <= temp_data[255:224] ; // 載入第8段
                    3'd7: data_out_ns <= data_out ;           // 最後一段，正常左移
                    default: data_out_ns <= data_out ;
                endcase
            end else begin
                // 正常的左移操作
                data_out_ns <= data_out << 1;
            end
        end else begin
            // 非temp_data模式的正常左移
            data_out_ns <= data_out << 1;
        end
    end else begin	
        data_out_ns <= data_out;
    end
end


always@(posedge clk_2MHZ) begin 
	if (!rst) 
		data_out = 0;	
	else
		data_out = data_out_ns;
	
end 


	


One_Shot_Rst_V2 
	#(	.cnt_max (10),
		.cnt_bit (4) )
	DOXP_rst(
		.control(CMD),
		.instruction(16'h33),
		.clk(clk_2MHZ),
		.rst(rst),
		// .OneShotRst(Power_Ctr_RstOnce),
		.data_in(Data),       
		.data_out (IIC_START)
    );	
	
	
// 新增：用於temp_data傳輸的計數器和模式控制
reg [2:0] temp_data_index;
reg temp_data_mode;
reg [4:0] temp_data_bit_count;

// 新增：temp_data選擇邏輯
reg [31:0] selected_temp_data;
always@(*) begin
    case(temp_data_index)
        3'd0: selected_temp_data = temp_data[31:0];
        3'd1: selected_temp_data = temp_data[63:32];
        3'd2: selected_temp_data = temp_data[95:64];
        3'd3: selected_temp_data = temp_data[127:96];
        3'd4: selected_temp_data = temp_data[159:128];
        3'd5: selected_temp_data = temp_data[191:160];
        3'd6: selected_temp_data = temp_data[223:192];
        3'd7: selected_temp_data = temp_data[255:224];
        default: selected_temp_data = 32'h0;
    endcase
end

// 修正：temp_data傳輸控制邏輯
always@(posedge clk_2MHZ) begin
    if(!rst) begin
        temp_data_mode <= 1'b0;
        temp_data_index <= 3'd0;
        temp_data_bit_count <= 5'd0;
    end else begin
        if(CS_fall && {CMD,Data}==32'h00ff0005) begin
            // 開始temp_data傳輸
            temp_data_mode <= 1'b1;
            temp_data_index <= 3'd0;
            temp_data_bit_count <= 5'd0;
        end else if(temp_data_mode && SCLK_rise && CS_low) begin
            // 每個SCLK_rise遞增bit計數
            temp_data_bit_count <= temp_data_bit_count + 1;
            
            // 檢查是否需要切換到下一段
            if(temp_data_bit_count == 5'd31) begin
                // 完成當前32位元段
                temp_data_bit_count <= 5'd0;
                if(temp_data_index == 3'd7) begin
                    // 完成所有8段，退出模式
                    temp_data_mode <= 1'b0;
                    temp_data_index <= 3'd0;
                end else begin
                    // 切換到下一段
                    temp_data_index <= temp_data_index + 1;
                end
            end
        end else if(CS_rise) begin
            // CS拉高時重置模式
            temp_data_mode <= 1'b0;
            temp_data_index <= 3'd0;
            temp_data_bit_count <= 5'd0;
        end
    end
end

// 在 spi.v 檔案的末端，endmodule 之前

// 用於從 16 個 SPI_Data_Get 實例接收資料的內部 wire 陣列
wire [15:0] i2c_address_data_internal [15:0];

genvar i_addr;
generate
    for (i_addr = 0; i_addr < 16; i_addr = i_addr + 1) begin : I2C_ADDR_REGS
        SPI_Data_Get addr_inst (
            .clk(clk_2MHZ),
            .CS(CS),          // 直接使用 spi.v 內部的 CS
            .CMD(CMD),        // 直接使用 spi.v 內部的 CMD
            .DataIn(Data),    // 直接使用 spi.v 內部的 Data
            .rst(rst),

            .DefaultValue(16'h48), // 預設位址為 0x48
            // .DefaultValue(16'h4B), // 預設位址為 0x48


            // 根據迴圈變數設定唯一的 CMDValue (0x5000 到 0x500F)
            .CMDValue(16'h5000 + i_addr),
            // .CMDValue(16'h0050 + i_addr),

            // 連接到對應的內部 wire 陣列成員
            .DataOut(i2c_address_data_internal[i_addr])
        );
    end
endgenerate

// 新增另一個 generate 區塊，將 16 組 8 位元位址合併到 128 位元的輸出埠
genvar k;
generate 
    for(k = 0; k < 16; k = k + 1) begin : ADDR_ASSIGN
         // 從 16 位元的 DataOut 中取出完整的低 8 位元
        assign iic_addresses_out[(k*8)+7 : (k*8)] = i2c_address_data_internal[k][7:0];
    end
endgenerate


endmodule