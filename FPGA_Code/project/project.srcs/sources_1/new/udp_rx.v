`timescale 1ns / 1ps
//****************************************************************************************//
// 模块名称: udp_rx (64-bit 终极版)
// 适配 IP : Xilinx 10G/25G Ethernet Subsystem
// 设计风格: 原子哥三段式状态机 (One-Hot)
// 核心功能: 严格校验目标 MAC、双向 IP、双向端口，并从 64-bit 数据流中精准提取定长 Payload。
//****************************************************************************************//

module udp_rx #(
    // FPGA 开发板自身参数 (接收目标)
    parameter BOARD_MAC  = 48'h00_11_22_33_44_55,
    parameter BOARD_IP   = {8'd192, 8'd168, 8'd5, 8'd100},
    parameter BOARD_PORT = 16'd1234,
    
    // 电脑上位机参数 (发送源，用于防伪过滤)
    parameter DES_MAC    = 48'h4c_74_a7_42_4a_b1,
    parameter DES_IP     = {8'd192, 8'd168, 8'd5, 8'd99},
    parameter DES_PORT   = 16'd6000
)(
    input                sys,           // 接收核心时钟 (rx_core_clk_0)
    input                rst_n,         // 系统复位信号 (低电平有效)

    // AXI-Stream 接收接口
    input                rx_en_out,     // tvalid (数据有效标志)
    input       [63:0]   rx_data_out,   // tdata  (64位数据)
    input       [7:0]    rx_keep_out,   // tkeep  (有效字节掩码)
    input                last_data,     // tlast  (包尾指示)
    input                erro,          // tuser  (错误包指示，如FCS校验失败)

    // 解析出的纯有效载荷输出 (对齐并提取完毕的纯净数据)
    output reg  [63:0]   outdata,
    output reg           out_valid
);

    // ============================================================
    // AXI-Stream 小端转网络大端函数 (接收端必须反转才能正确解析网络头)
    // ============================================================
    function [63:0] endian_swap;
        input [63:0] data_in;
        begin
            endian_swap = {data_in[7:0],   data_in[15:8],  data_in[23:16], data_in[31:24],
                           data_in[39:32], data_in[47:40], data_in[55:48], data_in[63:56]};
        end
    endfunction

    // 协议类型常量
    localparam  ETH_TYPE_IP = 16'h0800 ; // 以太网协议类型 IPv4
    localparam  UDP_TYPE    = 8'd17    ; // UDP协议类型 (十进制17)

    // 独热码状态定义
    localparam  st_idle    = 4'b0001; // 初始状态，等待接收第一拍数据
    localparam  st_rx_head = 4'b0010; // 接收并解析 MAC/IP/UDP 报头
    localparam  st_rx_data = 4'b0100; // 接收有效数据载荷
    localparam  st_rx_end  = 4'b1000; // 接收结束或丢弃等待态

    // 状态机寄存器
    reg  [3:0]   cur_state       ;
    reg  [3:0]   next_state      ;
                                 
    reg          skip_en         ; // 控制状态流转前进的使能信号
    reg          error_en        ; // 遇到非法包、错包时的抛弃使能信号
    reg  [3:0]   cnt             ; // 节拍计数器
    reg  [47:0]  data_remainder  ; // 跨字拼接缓存器 (存下前一拍多出的数据)



    // 格式化当前拍收到的数据（反转为方便人类阅读的大端序）
    wire [63:0]  current_data = endian_swap(rx_data_out);

    //*****************************************************
    //**                    核心状态机逻辑
    //*****************************************************

    // (一) 同步时序描述状态转移
    always @(posedge sys or negedge rst_n) begin
        if(!rst_n)
            cur_state <= st_idle;  
        else
            cur_state <= next_state;
    end

    // (二) 组合逻辑判断状态转移条件
    always @(*) begin
        next_state = st_idle;
        case(cur_state)
            st_idle : begin                                     
                if(skip_en) 
                    next_state = st_rx_head;
                else if(error_en)
                    next_state = st_rx_end;
                else
                    next_state = st_idle;    
            end
            st_rx_head : begin                                 
                if(skip_en) 
                    next_state = st_rx_data;
                else if(error_en) 
                    next_state = st_rx_end;    
                else
                    next_state = st_rx_head;    
            end               
            st_rx_data : begin                                  
                if(skip_en)
                    next_state = st_idle;
                else if(error_en)
                    next_state = st_rx_end;
                else
                    next_state = st_rx_data;    
            end                           
            st_rx_end : begin                                   
                if(skip_en)
                    next_state = st_idle;
                else
                    next_state = st_rx_end;          
            end
            default : next_state = st_idle;
        endcase                                          
    end    

    // (三) 时序逻辑执行状态动作与数据解析
    always @(posedge sys or negedge rst_n) begin
        if(!rst_n) begin
            skip_en        <= 1'b0;
            error_en       <= 1'b0;
            cnt            <= 4'd0;
            data_remainder <= 48'd0;
            out_valid      <= 1'b0;
            outdata        <= 64'd0;
        end
        else begin
            // 默认每拍拉低，依靠条件触发
            skip_en   <= 1'b0;
            error_en  <= 1'b0;  
            cnt <= 8'd0;
            case(next_state)
                st_idle : begin
                    
                    if(rx_en_out) begin 
                        // Beat 0: 第一拍，校验目的 MAC (位于该拍的高 48 位)
                        // 允许发送给自己的 MAC，或者广播 MAC
                        if((current_data[63:16] == BOARD_MAC) || (current_data[63:16] == 48'hff_ff_ff_ff_ff_ff)) 
                        begin
                            skip_en <= 1'b1;  // MAC 匹配，正常进入报头解析
                            //out_valid <= 1'b0;   // 新包到来时清零 valid，等 st_rx_data 重新拉高
                        end
                        else
                            error_en <= 1'b1; // MAC 不匹配，去 END 状态抛弃该包
                    end
                end

                st_rx_head : begin
                    if(rx_en_out) begin
                        cnt <= cnt + 4'd1;
                        if(cnt == 4'd0) begin
                            // Beat 1: 校验 IPv4 协议字段 (0x0800)
                            if(current_data[31:16] != ETH_TYPE_IP) error_en <= 1'b1;
                        end
                        else if(cnt == 4'd1) begin
                            // Beat 2: 校验 UDP 协议类型 (17) 
                            if(current_data[7:0] != UDP_TYPE) error_en <= 1'b1;
                        end
                        else if(cnt == 4'd2) begin
                            // Beat 3: 严格校验源 IP (电脑) 和目的 IP 高16位 (板子)
                            if(current_data[47:16] != DES_IP || current_data[15:0] != BOARD_IP[31:16])
                                error_en <= 1'b1;
                        end
                        else if(cnt == 4'd3) begin
                            // Beat 4: 严格校验目的 IP 低16位、发送端端口、接收端端口
                            if(current_data[63:48] != BOARD_IP[15:0] || 
                               current_data[47:32] != DES_PORT || 
                               current_data[31:16] != BOARD_PORT)
                                error_en <= 1'b1;
                        end
                        else if(cnt == 4'd4) begin
                            // Beat 5: 到达 UDP Payload 的边界！
                            // 此时 current_data[47:0] 包含真实载荷的前 6 个字节，存入缓存。
                            data_remainder <= current_data[47:0];
                            skip_en <= 1'b1;  // 报头解析完成，进入数据拼接状态
                            cnt <= 4'd0;
                        end

                        // 防护机制：如果报头还没收完就碰到了 tlast (说明包被截断了，是个残包)
                        if(last_data) error_en <= 1'b1;
                    end  
                end

                st_rx_data : begin         
                    if(rx_en_out) begin
                        // Beat 6: 终极缝合！
                        // 将上一拍缓存的前 6 字节，与当前拍的前 2 字节完美拼接成 64-bit 完整数据
                        outdata <= {data_remainder, current_data[63:48]};
                        
                        // 只要底层物理 MAC 层没有报 CRC 错误，就输出有效数据！
                        // out_valid 拉高后保持，直到 st_idle 清零
                        if(!erro) out_valid <= 1'b1; 
                        // 判断是否包结束
                        if(last_data) begin
                            skip_en <= 1'b1;  // 包正好结束，返回 IDLE
                        end else begin
                            error_en <= 1'b1; // 包还没结束(包含多余以太网填充 Padding)，去 END 状态等待它流完
                        end
                     
                    end  
                end    

                st_rx_end : begin                               
                    // 接收结束或丢弃状态：静静地等待 last_data 脉冲把该帧的残留数据全部冲刷掉
                    if((rx_en_out == 1'b0) || (rx_en_out && last_data))
                        skip_en <= 1'b1; 
                end    

                default : ;
            endcase                                                        
        end
    end

endmodule