`timescale 1ns / 1ps

module _10G_ethernet(
    input  wire [1-1:0] gt_rxp_in,   // 高速串行接收端正极信号 (接收光模块数据)
    input  wire [1-1:0] gt_rxn_in,   // 高速串行接收端负极信号 (接收光模块数据)
    output wire [1-1:0] gt_txp_out,  // 高速串行发送端正极信号 (发送数据给光模块)
    output wire [1-1:0] gt_txn_out,  // 高速串行发送端负极信号 (发送数据给光模块)


    input  wire sys_reset,           // 系统全局异步复位输入 (通常为高电平有效，复位整个 IP)
    input  wire gt_refclk_p,         // GT 收发器专用的差分参考时钟正极 (必须接板卡上的低抖动高精度晶振，通常为 156.25MHz 或 161.13MHz)
    input  wire gt_refclk_n,         // GT 收发器专用的差分参考时钟负极
    input  wire dclk_p,              // 慢速系统时钟正极 (提供给 IP 内部状态机、DRP 接口或 AXI-Lite 寄存器配置使用，一般可接 100MHz)
    input  wire dclk_n,              // 慢速系统时钟负极
    output wire SFP0_TX_DISABLE      // SFP 激光器使能 (必须拉低才能发光)
);
// 强制拉低 SFP TX DISABLE，使能光模块激光器发光
assign SFP0_TX_DISABLE = 1'b1;
// 例化差分输入缓冲器，将差分系统时钟转换为内部单端系统时钟
  wire dclk;
  IBUFDS IBUFDS_dclk (
      .O  (dclk),   // 转换后的单端时钟，供给内部逻辑和 IP 使用
      .I  (dclk_p), // 差分时钟正端
      .IB (dclk_n)  // 差分时钟负端
  );

//// AXI_0 interface ports (修复了悬空问题，接入时钟和默认值)
  wire s_axi_aclk_0    = dclk;
  wire s_axi_aresetn_0 = ~sys_reset;
  wire [31:0] s_axi_awaddr_0 = 32'd0;
  wire s_axi_awvalid_0 = 1'b0;
  (* dont_touch = "true" *) wire s_axi_awready_0;
  wire [31:0] s_axi_wdata_0  = 32'd0;
  wire [3:0]  s_axi_wstrb_0  = 4'd0;
  wire s_axi_wvalid_0  = 1'b0;
  (* dont_touch = "true" *) wire s_axi_wready_0;
  (* dont_touch = "true" *) wire [1:0] s_axi_bresp_0;
  (* dont_touch = "true" *) wire s_axi_bvalid_0;
  wire s_axi_bready_0  = 1'b1;
  wire [31:0] s_axi_araddr_0 = 32'd0;
  wire s_axi_arvalid_0 = 1'b0;
  (* dont_touch = "true" *) wire s_axi_arready_0;
  (* dont_touch = "true" *) wire [31:0] s_axi_rdata_0;
  (* dont_touch = "true" *) wire [1:0] s_axi_rresp_0;
  (* dont_touch = "true" *) wire s_axi_rvalid_0;
  wire s_axi_rready_0  = 1'b1;
  wire pm_tick_0       = 1'b0;

  wire stat_reg_compare_0;
  wire gt_loopback_out_0;
  wire block_lock_led_0;
  
    wire rx_core_clk_0;
    wire rx_clk_out_0;
    wire tx_clk_out_0;
    assign rx_core_clk_0 = dclk;

//// RX_0 Signals
  wire rx_reset_0 = sys_reset;
  wire user_rx_reset_0;
  wire rxrecclkout_0;

//// RX_0 User Interface Signals
  wire rx_axis_tvalid_0;
  wire [63:0] rx_axis_tdata_0;
  wire rx_axis_tlast_0;
  wire [7:0] rx_axis_tkeep_0;
  wire rx_axis_tuser_0;
  wire [55:0] rx_preambleout_0;

//// RX_0 Stats Signals
  wire stat_rx_block_lock_0;
  wire stat_rx_framing_err_valid_0;
  wire stat_rx_framing_err_0;
  wire stat_rx_hi_ber_0;
  wire stat_rx_valid_ctrl_code_0;
  wire stat_rx_bad_code_0;
  wire [1:0] stat_rx_total_packets_0;
  wire stat_rx_total_good_packets_0;
  wire [3:0] stat_rx_total_bytes_0;
  wire [13:0] stat_rx_total_good_bytes_0;
  wire stat_rx_packet_small_0;
  wire stat_rx_jabber_0;
  wire stat_rx_packet_large_0;
  wire stat_rx_oversize_0;
  wire stat_rx_undersize_0;
  wire stat_rx_toolong_0;
  wire stat_rx_fragment_0;
  wire stat_rx_packet_64_bytes_0;
  wire stat_rx_packet_65_127_bytes_0;
  wire stat_rx_packet_128_255_bytes_0;
  wire stat_rx_packet_256_511_bytes_0;
  wire stat_rx_packet_512_1023_bytes_0;
  wire stat_rx_packet_1024_1518_bytes_0;
  wire stat_rx_packet_1519_1522_bytes_0;
  wire stat_rx_packet_1523_1548_bytes_0;
  wire [1:0] stat_rx_bad_fcs_0;
  wire stat_rx_packet_bad_fcs_0;
  wire [1:0] stat_rx_stomped_fcs_0;
  wire stat_rx_packet_1549_2047_bytes_0;
  wire stat_rx_packet_2048_4095_bytes_0;
  wire stat_rx_packet_4096_8191_bytes_0;
  wire stat_rx_packet_8192_9215_bytes_0;
  wire stat_rx_unicast_0;
  wire stat_rx_multicast_0;
  wire stat_rx_broadcast_0;
  wire stat_rx_vlan_0;
  wire stat_rx_inrangeerr_0;
  wire stat_rx_bad_preamble_0;
  wire stat_rx_bad_sfd_0;
  wire stat_rx_got_signal_os_0;
  wire stat_rx_test_pattern_mismatch_0;
  wire stat_rx_truncated_0;
  wire stat_rx_local_fault_0;
  wire stat_rx_remote_fault_0;
  wire stat_rx_internal_local_fault_0;
  wire stat_rx_received_local_fault_0;
  wire stat_rx_status_0;

//// TX_0 Signals
  wire tx_reset_0 = sys_reset;
  wire user_tx_reset_0;

//// TX_0 User Interface Signals
  wire tx_axis_tready_0;
  wire tx_axis_tvalid_0;
  wire [63:0] tx_axis_tdata_0;
  wire tx_axis_tlast_0;
  wire [7:0] tx_axis_tkeep_0;
  wire tx_axis_tuser_0;
  wire tx_unfout_0;
  wire [55:0] tx_preamblein_0 = 56'd0; // 修复悬空

//// TX_0 Control Signals (修复悬空)
  wire ctl_tx_send_lfi_0  = 1'b0;
  wire ctl_tx_send_rfi_0  = 1'b0;
  wire ctl_tx_send_idle_0 = 1'b0;

//// TX_0 Stats Signals
  wire stat_tx_total_packets_0;
  wire [3:0] stat_tx_total_bytes_0;
  wire stat_tx_total_good_packets_0;
  wire [13:0] stat_tx_total_good_bytes_0;
  wire stat_tx_packet_64_bytes_0;
  wire stat_tx_packet_65_127_bytes_0;
  wire stat_tx_packet_128_255_bytes_0;
  wire stat_tx_packet_256_511_bytes_0;
  wire stat_tx_packet_512_1023_bytes_0;
  wire stat_tx_packet_1024_1518_bytes_0;
  wire stat_tx_packet_1519_1522_bytes_0;
  wire stat_tx_packet_1523_1548_bytes_0;
  wire stat_tx_packet_small_0;
  wire stat_tx_packet_large_0;
  wire stat_tx_packet_1549_2047_bytes_0;
  wire stat_tx_packet_2048_4095_bytes_0;
  wire stat_tx_packet_4096_8191_bytes_0;
  wire stat_tx_packet_8192_9215_bytes_0;
  wire stat_tx_unicast_0;
  wire stat_tx_multicast_0;
  wire stat_tx_broadcast_0;
  wire stat_tx_vlan_0;
  wire stat_tx_bad_fcs_0;
  wire stat_tx_frame_error_0;
  wire stat_tx_local_fault_0;

   wire gtwiz_reset_tx_datapath_0;
   wire gtwiz_reset_rx_datapath_0;
   assign gtwiz_reset_tx_datapath_0 = 1'b0; 
   assign gtwiz_reset_rx_datapath_0 = 1'b0; 

   wire gtpowergood_out_0;
   wire [2:0] txoutclksel_in_0;
   wire [2:0] rxoutclksel_in_0;

   assign txoutclksel_in_0 = 3'b101;
   assign rxoutclksel_in_0 = 3'b101;
   assign rx_block_lock_led_0 = block_lock_led_0 & stat_rx_status_0;
  wire [31:0] user_reg0_0;

   wire qpllreset_in_0;
   assign qpllreset_in_0 = 1'b0;
  wire  [4:0 ]completion_status_0;
  wire  gt_refclk_out;

xxv_ethernet_0 DUT
(
    .gt_rxp_in (gt_rxp_in),
    .gt_rxn_in (gt_rxn_in),
    .gt_txp_out (gt_txp_out),
    .gt_txn_out (gt_txn_out),
    .tx_clk_out_0 (tx_clk_out_0),
    .rx_core_clk_0 (rx_core_clk_0),
    .rx_clk_out_0 (rx_clk_out_0),
 
    .s_axi_aclk_0 (s_axi_aclk_0),
    .s_axi_aresetn_0 (s_axi_aresetn_0),
    .s_axi_awaddr_0 (s_axi_awaddr_0),
    .s_axi_awvalid_0 (s_axi_awvalid_0),
    .s_axi_awready_0 (s_axi_awready_0),
    .s_axi_wdata_0 (s_axi_wdata_0),
    .s_axi_wstrb_0 (s_axi_wstrb_0),
    .s_axi_wvalid_0 (s_axi_wvalid_0),
    .s_axi_wready_0 (s_axi_wready_0),
    .s_axi_bresp_0 (s_axi_bresp_0),
    .s_axi_bvalid_0 (s_axi_bvalid_0),
    .s_axi_bready_0 (s_axi_bready_0),
    .s_axi_araddr_0 (s_axi_araddr_0),
    .s_axi_arvalid_0 (s_axi_arvalid_0),
    .s_axi_arready_0 (s_axi_arready_0),
    .s_axi_rdata_0 (s_axi_rdata_0),
    .s_axi_rresp_0 (s_axi_rresp_0),
    .s_axi_rvalid_0 (s_axi_rvalid_0),
    .s_axi_rready_0 (s_axi_rready_0),
    .pm_tick_0 (pm_tick_0),
    .rx_reset_0 (rx_reset_0),
    .user_rx_reset_0 (user_rx_reset_0),
    .rxrecclkout_0 (rxrecclkout_0),

    .user_reg0_0 (user_reg0_0),

//// RX User Interface Signals
    .rx_axis_tvalid_0 (rx_axis_tvalid_0),
    .rx_axis_tdata_0 (rx_axis_tdata_0),
    .rx_axis_tlast_0 (rx_axis_tlast_0),
    .rx_axis_tkeep_0 (rx_axis_tkeep_0),
    .rx_axis_tuser_0 (rx_axis_tuser_0),
    .rx_preambleout_0 (rx_preambleout_0),

//// RX Stats Signals
    .stat_rx_block_lock_0 (stat_rx_block_lock_0),
    .stat_rx_framing_err_valid_0 (stat_rx_framing_err_valid_0),
    .stat_rx_framing_err_0 (stat_rx_framing_err_0),
    .stat_rx_hi_ber_0 (stat_rx_hi_ber_0),
    .stat_rx_valid_ctrl_code_0 (stat_rx_valid_ctrl_code_0),
    .stat_rx_bad_code_0 (stat_rx_bad_code_0),
    .stat_rx_total_packets_0 (stat_rx_total_packets_0),
    .stat_rx_total_good_packets_0 (stat_rx_total_good_packets_0),
    .stat_rx_total_bytes_0 (stat_rx_total_bytes_0),
    .stat_rx_total_good_bytes_0 (stat_rx_total_good_bytes_0),
    .stat_rx_packet_small_0 (stat_rx_packet_small_0),
    .stat_rx_jabber_0 (stat_rx_jabber_0),
    .stat_rx_packet_large_0 (stat_rx_packet_large_0),
    .stat_rx_oversize_0 (stat_rx_oversize_0),
    .stat_rx_undersize_0 (stat_rx_undersize_0),
    .stat_rx_toolong_0 (stat_rx_toolong_0),
    .stat_rx_fragment_0 (stat_rx_fragment_0),
    .stat_rx_packet_64_bytes_0 (stat_rx_packet_64_bytes_0),
    .stat_rx_packet_65_127_bytes_0 (stat_rx_packet_65_127_bytes_0),
    .stat_rx_packet_128_255_bytes_0 (stat_rx_packet_128_255_bytes_0),
    .stat_rx_packet_256_511_bytes_0 (stat_rx_packet_256_511_bytes_0),
    .stat_rx_packet_512_1023_bytes_0 (stat_rx_packet_512_1023_bytes_0),
    .stat_rx_packet_1024_1518_bytes_0 (stat_rx_packet_1024_1518_bytes_0),
    .stat_rx_packet_1519_1522_bytes_0 (stat_rx_packet_1519_1522_bytes_0),
    .stat_rx_packet_1523_1548_bytes_0 (stat_rx_packet_1523_1548_bytes_0),
    .stat_rx_bad_fcs_0 (stat_rx_bad_fcs_0),
    .stat_rx_packet_bad_fcs_0 (stat_rx_packet_bad_fcs_0),
    .stat_rx_stomped_fcs_0 (stat_rx_stomped_fcs_0),
    .stat_rx_packet_1549_2047_bytes_0 (stat_rx_packet_1549_2047_bytes_0),
    .stat_rx_packet_2048_4095_bytes_0 (stat_rx_packet_2048_4095_bytes_0),
    .stat_rx_packet_4096_8191_bytes_0 (stat_rx_packet_4096_8191_bytes_0),
    .stat_rx_packet_8192_9215_bytes_0 (stat_rx_packet_8192_9215_bytes_0),
    .stat_rx_unicast_0 (stat_rx_unicast_0),
    .stat_rx_multicast_0 (stat_rx_multicast_0),
    .stat_rx_broadcast_0 (stat_rx_broadcast_0),
    .stat_rx_vlan_0 (stat_rx_vlan_0),
    .stat_rx_inrangeerr_0 (stat_rx_inrangeerr_0),
    .stat_rx_bad_preamble_0 (stat_rx_bad_preamble_0),
    .stat_rx_bad_sfd_0 (stat_rx_bad_sfd_0),
    .stat_rx_got_signal_os_0 (stat_rx_got_signal_os_0),
    .stat_rx_test_pattern_mismatch_0 (stat_rx_test_pattern_mismatch_0),
    .stat_rx_truncated_0 (stat_rx_truncated_0),
    .stat_rx_local_fault_0 (stat_rx_local_fault_0),
    .stat_rx_remote_fault_0 (stat_rx_remote_fault_0),
    .stat_rx_internal_local_fault_0 (stat_rx_internal_local_fault_0),
    .stat_rx_received_local_fault_0 (stat_rx_received_local_fault_0),
   .stat_rx_status_0 (stat_rx_status_0),

  .tx_reset_0 (tx_reset_0),
  .user_tx_reset_0 (user_tx_reset_0),
//// TX User Interface Signals
    .tx_axis_tready_0 (tx_axis_tready_0),
    .tx_axis_tvalid_0 (tx_axis_tvalid_0),
    .tx_axis_tdata_0 (tx_axis_tdata_0),
    .tx_axis_tlast_0 (tx_axis_tlast_0),
    .tx_axis_tkeep_0 (tx_axis_tkeep_0),
    .tx_axis_tuser_0 (tx_axis_tuser_0),
    .tx_unfout_0 (tx_unfout_0),
    .tx_preamblein_0 (tx_preamblein_0),

//// TX Control Signals
    .ctl_tx_send_lfi_0 (ctl_tx_send_lfi_0),
    .ctl_tx_send_rfi_0 (ctl_tx_send_rfi_0),
    .ctl_tx_send_idle_0 (ctl_tx_send_idle_0),

//// TX Stats Signals
    .stat_tx_total_packets_0 (stat_tx_total_packets_0),
    .stat_tx_total_bytes_0 (stat_tx_total_bytes_0),
    .stat_tx_total_good_packets_0 (stat_tx_total_good_packets_0),
    .stat_tx_total_good_bytes_0 (stat_tx_total_good_bytes_0),
    .stat_tx_packet_64_bytes_0 (stat_tx_packet_64_bytes_0),
    .stat_tx_packet_65_127_bytes_0 (stat_tx_packet_65_127_bytes_0),
    .stat_tx_packet_128_255_bytes_0 (stat_tx_packet_128_255_bytes_0),
    .stat_tx_packet_256_511_bytes_0 (stat_tx_packet_256_511_bytes_0),
    .stat_tx_packet_512_1023_bytes_0 (stat_tx_packet_512_1023_bytes_0),
    .stat_tx_packet_1024_1518_bytes_0 (stat_tx_packet_1024_1518_bytes_0),
    .stat_tx_packet_1519_1522_bytes_0 (stat_tx_packet_1519_1522_bytes_0),
    .stat_tx_packet_1523_1548_bytes_0 (stat_tx_packet_1523_1548_bytes_0),
    .stat_tx_packet_small_0 (stat_tx_packet_small_0),
    .stat_tx_packet_large_0 (stat_tx_packet_large_0),
    .stat_tx_packet_1549_2047_bytes_0 (stat_tx_packet_1549_2047_bytes_0),
    .stat_tx_packet_2048_4095_bytes_0 (stat_tx_packet_2048_4095_bytes_0),
    .stat_tx_packet_4096_8191_bytes_0 (stat_tx_packet_4096_8191_bytes_0),
    .stat_tx_packet_8192_9215_bytes_0 (stat_tx_packet_8192_9215_bytes_0),
    .stat_tx_unicast_0 (stat_tx_unicast_0),
    .stat_tx_multicast_0 (stat_tx_multicast_0),
    .stat_tx_broadcast_0 (stat_tx_broadcast_0),
    .stat_tx_vlan_0 (stat_tx_vlan_0),
    .stat_tx_bad_fcs_0 (stat_tx_bad_fcs_0),
    .stat_tx_frame_error_0 (stat_tx_frame_error_0),
    .stat_tx_local_fault_0 (stat_tx_local_fault_0),

    .gtwiz_reset_tx_datapath_0 (gtwiz_reset_tx_datapath_0),
    .gtwiz_reset_rx_datapath_0 (gtwiz_reset_rx_datapath_0),
    .gtpowergood_out_0 (gtpowergood_out_0),
    .txoutclksel_in_0 (txoutclksel_in_0),
    .rxoutclksel_in_0 (rxoutclksel_in_0),
    .qpllreset_in_0 (qpllreset_in_0),
    .gt_refclk_p (gt_refclk_p),
    .gt_refclk_n (gt_refclk_n),
    .gt_refclk_out (gt_refclk_out),
    .sys_reset (sys_reset),
    .dclk (dclk)
);

// =========================================================================
  // 【新增：TX 数据递增发送逻辑 (运行在 tx_clk_out_0 时钟域)】
  // =========================================================================



  udp_tx (
    .clk(tx_clk_out_0),
    .rst_n(~sys_reset),
    .adc1_data(64'h123456789022),
    .adc2_data(64'h123456789022),
    .adc3_data(64'h123456789022),
    .adc4_data(64'h123456789022),
    .adc5_data(64'h123456789022),
    .adc6_data(64'h123456789022),
    .adc7_data(64'h123456789022),
    .adc8_data(64'h123456789022),
    .adc9_data(64'h123456789022),
    .adc10_data(64'h123456789022),
    .adc11_data(64'h123456789022),
    .adc12_data(64'h123456789022),
    .adc13_data(64'h123456789022),
    .adc14_data(64'h123456789022),
    .adc15_data(64'h123456789022),
    .adc16_data(64'h123456789022),
    .tx_en(tx_axis_tready_0),
    //.tx_en(1'b0),
    .tx_en_out(tx_axis_tvalid_0),
    .tx_data_out(tx_axis_tdata_0),
    .tx_keep_out(tx_axis_tkeep_0),
    .last_data(tx_axis_tlast_0)
);
  assign tx_axis_tuser_0  = 1'b0;   

wire [63:0] udp_rx_outdata;
wire        udp_rx_out_valid;

  // 例化 udp_rx 模块
  udp_rx #(
      // 这些参数必须与你在电脑端 Python 脚本里发送时的参数对应
      .BOARD_MAC (48'h00_11_22_33_44_55),
      .BOARD_IP  ({8'd192, 8'd168, 8'd5, 8'd100}),
      .BOARD_PORT(16'd1234),
      
      .DES_MAC   (48'h4c_74_a7_42_4a_b1),
      .DES_IP    ({8'd192, 8'd168, 8'd5, 8'd99}),
      .DES_PORT  (16'd6000)
  ) udp_rx_inst (
      .sys         (rx_core_clk_0),         // 接收核心时钟
      .rst_n       (~sys_reset),            // 系统复位（低有效）

      // 连接到底层 10G IP 核的接收端输出引脚
      .rx_en_out   (rx_axis_tvalid_0),      // 数据有效
      .rx_data_out (rx_axis_tdata_0),       // 64-bit 原始数据流
      .rx_keep_out (rx_axis_tkeep_0),       // 有效字节掩码
      .last_data   (rx_axis_tlast_0),       // 包尾指示
      .erro        (rx_axis_tuser_0),       // 底层硬件报错标志（如FCS错误）

      // 模块解析出来的纯 64-bit 载荷数据
      .outdata     (udp_rx_outdata),
      .out_valid   (udp_rx_out_valid)
  );
  // =========================================================================
// 1. 发送端 ILA (同步于 tx_clk_out_0)
  ila_0 ila_tx_inst (
      .clk    (tx_clk_out_0),     // 发送时钟
      .probe0 (tx_axis_tvalid_0), // 发送数据有效信号
      .probe1 (tx_axis_tlast_0),  // 发送包尾指示
      .probe2 (tx_axis_tdata_0)   // 64-bit 发送数据
  );

  // 2. 接收端 ILA (同步于 rx_core_clk_0)
  ila_0 ila_rx_inst (
      .clk    (rx_core_clk_0),    // 接收时钟
      .probe0 (rx_axis_tvalid_0), // 接收数据有效信号
      .probe1 (rx_axis_tlast_0),  // 接收包尾指示
      .probe2 (rx_axis_tdata_0)   // 64-bit 接收数据
  );
  // 3. 接收数据 ILA (同步于 rx_core_clk_0)
  ila_0 ila_r_cmd_inst (
      .clk    (rx_core_clk_0),     // 接收时钟
      .probe0 (rx_axis_tuser_0),   //  底层硬件报错标志
      .probe1 (udp_rx_out_valid),  // 数据有效
      .probe2 (udp_rx_outdata)     // 64-bit 接收数据
  ); 


endmodule