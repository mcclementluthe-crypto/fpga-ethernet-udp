`timescale 1ns / 1ps

module udp_tx #(
    parameter BOARD_MAC  = 48'h00_11_22_33_44_55,
    parameter BOARD_IP   = {8'd192, 8'd168, 8'd5, 8'd100},
    parameter BOARD_PORT = 16'd1234,
    parameter DES_MAC    = 48'h4c_74_a7_42_4a_b1,
    parameter DES_IP     = {8'd192, 8'd168, 8'd5, 8'd99},
    parameter DES_PORT   = 16'd6000,
    parameter DELAY_MAX = 32'd100
)(
    input                clk,
    input                rst_n,
    input        [63:0]  adc1_data,
    input        [63:0]  adc2_data,
    input        [63:0]  adc3_data,
    input        [63:0]  adc4_data,
    input        [63:0]  adc5_data,
    input        [63:0]  adc6_data,
    input        [63:0]  adc7_data,
    input        [63:0]  adc8_data,
    input        [63:0]  adc9_data,
    input        [63:0]  adc10_data,
    input        [63:0]  adc11_data,
    input        [63:0]  adc12_data,
    input        [63:0]  adc13_data,
    input        [63:0]  adc14_data,
    input        [63:0]  adc15_data,
    input        [63:0]  adc16_data,
    input                tx_en,

    output reg           tx_en_out,
    output reg  [63:0]   tx_data_out,
    output reg  [7:0]    tx_keep_out,
    output reg           last_data
);

    // ============================================================
    // AXI-Stream ��С���ֽڷ�ת
    // ============================================================
    function [63:0] endian_swap;
        input [63:0] data_in;
        begin
            endian_swap = {data_in[7:0],   data_in[15:8],  data_in[23:16], data_in[31:24],
                           data_in[39:32], data_in[47:40], data_in[55:48], data_in[63:56]};
        end
    endfunction

    localparam [15:0] TOTAL_NUM = 16'd156;   
    localparam [15:0] UDP_NUM   = 16'd136;   
    localparam [4:0]  DATA_CYCLES = 5'd16;   

    localparam ST_IDLE      = 4'd0;
    localparam ST_CHECKSUM  = 4'd1;
    localparam ST_HEADER    = 4'd2;
    localparam ST_DATA      = 4'd3;

    reg [3:0]  cur_state, next_state;
    reg [3:0]  cnt;
    reg [4:0]  data_cnt;
    reg [15:0] ip_ident;
    reg [15:0] ip_checksum;
    reg [31:0] check_sum;

    reg [63:0] adc_buf [0:15];

    // ============================================================
    // ����������AXI-Stream ��ѹ�����ź� (Stall)
    // ֻҪ��������Ч���ݣ����ײ� MAC ˵û׼���ã��Ͷ��������߼���
    // ============================================================
    wire stall = (tx_en_out == 1'b1) && (tx_en == 1'b0);

    reg [31:0] delay_cnt;
    
    wire tx_en_rise = (tx_en) && (delay_cnt >= DELAY_MAX);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            delay_cnt <= 0;
        end else if (cur_state == ST_DATA && data_cnt == DATA_CYCLES - 1 && !stall) begin
            delay_cnt <= 0;
        end else if (delay_cnt < DELAY_MAX) begin
            delay_cnt <= delay_cnt + 1;
        end
    end

    // ��������
    always @(posedge clk) begin
        if (cur_state == ST_IDLE && tx_en_rise && !stall) begin
            adc_buf[0]  <= adc1_data; adc_buf[1]  <= adc2_data;
            adc_buf[2]  <= adc3_data; adc_buf[3]  <= adc4_data;
            adc_buf[4]  <= adc5_data; adc_buf[5]  <= adc6_data;
            adc_buf[6]  <= adc7_data; adc_buf[7]  <= adc8_data;
            adc_buf[8]  <= adc9_data; adc_buf[9]  <= adc10_data;
            adc_buf[10] <= adc11_data; adc_buf[11] <= adc12_data;
            adc_buf[12] <= adc13_data; adc_buf[13] <= adc14_data;
            adc_buf[14] <= adc15_data; adc_buf[15] <= adc16_data;
        end
    end

    // ״̬��ת (������ !stall ʱ��������ת)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) cur_state <= ST_IDLE;
        else if (!stall) cur_state <= next_state; // ����ʱ���ֵ�ǰ״̬
    end

    always @(*) begin
        next_state = cur_state;
        case (cur_state)
            ST_IDLE:     if (tx_en_rise) next_state = ST_CHECKSUM;
            ST_CHECKSUM: if (cnt == 3)   next_state = ST_HEADER;
            ST_HEADER:   if (cnt == 5)   next_state = ST_DATA;
            ST_DATA:     if (data_cnt == DATA_CYCLES - 1) next_state = ST_IDLE;
            default:                     next_state = ST_IDLE;
        endcase
    end

    // �������߼� (ȫ���� !stall ����)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt         <= 0;
            data_cnt    <= 0;
            ip_ident    <= 0;
            ip_checksum <= 0;
            check_sum   <= 0;
            tx_en_out   <= 0;
            tx_data_out <= 0;
            tx_keep_out <= 8'hFF;
            last_data   <= 0;
        end else if (!stall) begin  // ֻ�е��ײ�����ͨ��ʱ���Ÿ��·��ͼĴ���
            tx_en_out   <= 0;
            last_data   <= 0;
            tx_keep_out <= 8'hFF;

            case (cur_state)
                ST_IDLE: begin
                    cnt      <= 0;
                    data_cnt <= 0;
                    if (tx_en_rise) begin
                        ip_ident  <= ip_ident + 1;
                        check_sum <= 16'h4500 + TOTAL_NUM
                                   + (ip_ident + 1) + 16'h4000 + 16'h4011
                                   + BOARD_IP[31:16] + BOARD_IP[15:0]
                                   + DES_IP[31:16]   + DES_IP[15:0];
                    end
                end

                ST_CHECKSUM: begin
                    if (cnt == 3) cnt <= 0;
                    else cnt <= cnt + 1;

                    if (cnt == 0) check_sum <= check_sum[31:16] + check_sum[15:0];
                    else if (cnt == 1) check_sum <= check_sum[31:16] + check_sum[15:0];
                    else if (cnt == 2) ip_checksum <= ~check_sum[15:0];
                end

                ST_HEADER: begin
                    tx_en_out <= 1; // ���� Valid
                    
                    case (cnt)
                        0: tx_data_out <= endian_swap({DES_MAC, BOARD_MAC[47:32]});
                        1: tx_data_out <= endian_swap({BOARD_MAC[31:0], 16'h0800, 16'h4500});
                        2: tx_data_out <= endian_swap({TOTAL_NUM, ip_ident, 16'h4000, 16'h4011});
                        3: tx_data_out <= endian_swap({ip_checksum, BOARD_IP, DES_IP[31:16]});
                        4: tx_data_out <= endian_swap({DES_IP[15:0], BOARD_PORT, DES_PORT, UDP_NUM});
                        5: tx_data_out <= endian_swap({16'h0000, adc_buf[0][63:16]});
                    endcase

                    if (cnt == 5) cnt <= 0;
                    else cnt <= cnt + 1;
                end

                ST_DATA: begin
                    tx_en_out <= 1; // ���� Valid
                    
                    if (data_cnt == DATA_CYCLES - 1) begin
                        tx_data_out <= endian_swap({adc_buf[15][15:0], 48'd0});
                        tx_keep_out <= 8'b00000011; // ��ǰ 2 �ֽ���Ч
                        last_data   <= 1;           // ��־���Ľ���
                        data_cnt    <= 0;
                    end else begin
                        tx_data_out <= endian_swap({adc_buf[data_cnt][15:0], adc_buf[data_cnt+1][63:16]});
                        data_cnt    <= data_cnt + 1;
                    end
                end

                default: ;
            endcase
        end
    end

endmodule