# ZCU111 10G SFP+ UDP 以太网传输工程

基于 Xilinx ZCU111 (Zynq UltraScale+ RFSoC) 评估板的 10G 以太网 SFP+ 光口 UDP 数据传输 FPGA 设计。

## 工程概述

本工程实现了基于 ZCU111 开发板 SFP0 接口的 10Gbps 以太网 UDP 协议数据传输功能，包含 UDP 数据包的发送与接收逻辑，可用于高速数据采集、ADC 数据回传等场景。

### 主要特性

- **硬件平台**: Xilinx ZCU111 评估板 (Zynq UltraScale+ RFSoC ZU28DR)
- **以太网速率**: 10 Gbps (10GBase-R)
- **传输协议**: UDP/IPv4
- **数据位宽**: 64-bit AXI-Stream 接口
- **参考时钟**: GT 参考时钟 156.25 MHz，系统时钟 100 MHz
- **调试支持**: 集成 ILA (Integrated Logic Analyzer) 在线逻辑分析仪
- **支持通道**: 单路 SFP0 光口

## 目录结构

```
zcu111_sfp_8_17/
├── project/
│   ├── project.xpr              # Vivado 工程主文件
│   ├── project.srcs/
│   │   ├── sources_1/new/
│   │   │   ├── 10G_ethernet.v   # 顶层模块
│   │   │   ├── udp_tx.v         # UDP 发送模块
│   │   │   └── udp_rx.v         # UDP 接收模块
│   │   └── constrs_1/new/
│   │       └── xdc.xdc          # 引脚约束文件
│   ├── project.runs/
│   │   └── impl_1/
│   │       ├── _10G_ethernet.bit  # 编译生成的比特流文件
│   │       └── _10G_ethernet.ltx  # ILA 调试探针文件
│   └── ip_patch/                # IP 补丁脚本
└── README.md
```

## 模块说明

### 1. 顶层模块 `_10G_ethernet`

顶层模块例化了 10G Ethernet Subsystem IP 核、UDP 发送/接收模块以及 ILA 调试核，负责整体信号连接。

**主要接口**:

| 信号名 | 方向 | 位宽 | 说明 |
|--------|------|------|------|
| gt_rxp_in / gt_rxn_in | Input | 1 | GT 高速串行差分接收 (SFP RX) |
| gt_txp_out / gt_txn_out | Output | 1 | GT 高速串行差分发送 (SFP TX) |
| gt_refclk_p / gt_refclk_n | Input | 1 | GT 参考时钟差分输入 (156.25 MHz) |
| dclk_p / dclk_n | Input | 1 | 系统时钟差分输入 (100 MHz) |
| sys_reset | Input | 1 | 系统全局复位 (高电平有效) |
| SFP0_TX_DISABLE | Output | 1 | SFP 激光器使能控制 |

### 2. UDP 发送模块 `udp_tx`

实现 UDP 数据包的封装与发送，支持 16 路 64-bit 数据输入，自动完成以太网帧头、IP 头、UDP 头的封装和校验和计算。

**功能特点**:
- 状态机控制：IDLE → CHECKSUM → HEADER → DATA
- 自动计算 IP 首部校验和
- 支持背压处理 (AXI-Stream tready 反压)
- 数据包长度：156 字节 (含帧头)，UDP 载荷 136 字节
- 内置端序转换 (小端 ↔ 网络大端)

### 3. UDP 接收模块 `udp_rx`

实现 UDP 数据包的解析与过滤，严格校验 MAC 地址、IP 地址和端口号，提取有效载荷数据输出。

**校验规则**:
- 目的 MAC 地址校验 (支持广播包)
- 以太网协议类型校验 (0x0800 = IPv4)
- IP 协议类型校验 (17 = UDP)
- 源/目的 IP 地址双向校验
- 源/目的端口号双向校验
- FCS 错误帧过滤

**状态机**: IDLE → RX_HEAD → RX_DATA → RX_END

## 网络配置参数

默认网络参数可在 `10G_ethernet.v` 和 `udp_tx.v`、`udp_rx.v` 中通过 parameter 修改：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| BOARD_MAC | 00:11:22:33:44:55 | FPGA 板卡 MAC 地址 |
| BOARD_IP | 192.168.5.100 | FPGA 板卡 IP 地址 |
| BOARD_PORT | 1234 | FPGA UDP 监听端口 |
| DES_MAC | 4c:74:a7:42:4a:b1 | 上位机 MAC 地址 |
| DES_IP | 192.168.5.99 | 上位机 IP 地址 |
| DES_PORT | 6000 | 上位机 UDP 端口 |

## 引脚分配 (ZCU111)

| 信号 | FPGA 引脚 | IO 标准 | 说明 |
|------|-----------|---------|------|
| gt_refclk_p | Y31 | - | GT 参考时钟 P (Si5382) |
| gt_refclk_n | Y32 | - | GT 参考时钟 N |
| gt_rxp_in[0] | AA38 | - | SFP0 RX P (Bank 128) |
| gt_rxn_in[0] | AA39 | - | SFP0 RX N |
| gt_txp_out[0] | Y35 | - | SFP0 TX P |
| gt_txn_out[0] | Y36 | - | SFP0 TX N |
| dclk_p | AM15 | LVDS | 100MHz 系统时钟 P |
| dclk_n | AN15 | LVDS | 100MHz 系统时钟 N |
| sys_reset | AW4 | LVCMOS18 | 系统复位按键 |
| SFP0_TX_DISABLE | G12 | LVCMOS12 | SFP 激光器使能 |

## 使用说明

### 环境要求

- Xilinx Vivado 2020.1 或更高版本 (建议 2022.1+)
- Xilinx ZCU111 评估板
- SFP+ 光模块 (10GBASE-SR/LR) 或 SFP+ DAC 直连电缆
- 支持 10G 以太网的网卡 (如 Intel X520/X550、Mellanox ConnectX-3/4/5)
- 光纤或 DAC 直连网线

### 快速开始

1. **打开工程**
   - 启动 Vivado，点击 `Open Project`
   - 选择 `project/project.xpr` 文件打开工程

2. **修改网络参数 (可选)**
   - 根据你的网络环境，修改 `udp_tx.v` 和 `udp_rx.v` 中的 `BOARD_*` 和 `DES_*` 参数
   - 重新综合与实现

3. **生成比特流**
   - 点击 `Generate Bitstream` 编译工程 (如已有比特流可跳过)
   - 编译完成后比特流位于 `project/project.runs/impl_1/_10G_ethernet.bit`

4. **下载到 FPGA**
   - 连接 ZCU111 调试器 (USB-JTAG)
   - 给开发板上电
   - 在 Vivado 中点击 `Open Target` → `Auto Connect`
   - 右键点击 FPGA 器件，选择 `Program Device`
   - 选择比特流文件和 ltx 探针文件进行下载

5. **连接网络**
   - 将 SFP+ 光模块/DAC 插入 ZCU111 的 SFP0 接口
   - 另一端连接到电脑的 10G 网卡
   - 配置电脑网卡 IP 地址为 `192.168.5.99`，子网掩码 `255.255.255.0`

6. **测试通信**
   - 使用网络调试助手 (如 SocketTool、Wireshark) 向 `192.168.5.100:1234` 发送 UDP 数据包
   - FPGA 会自动回传 16 路 ADC 数据 (当前为测试数据 `0x123456789022`)
   - 使用 Wireshark 抓包可观察 UDP 数据包

### 注意事项

- **SFP_TX_DISABLE 信号**: 代码中默认设置为 `1'b1`，根据硬件设计可能需要改为 `1'b0` 才能点亮光模块激光器，请根据实际光模块手册调整
- **时钟频率**: 确保 dclk 输入为 100MHz，gt_refclk 为 156.25MHz
- **MAC 地址**: 首次使用建议修改为你自己的 MAC 地址，避免冲突
- **防火墙设置**: 确保电脑防火墙允许 UDP 端口 1234 和 6000 的通信

## 调试指南

工程集成了 3 个 ILA 探针，可用于在线调试：

1. **ila_tx_inst** (发送端，时钟域 tx_clk_out_0):
   - probe0: tx_axis_tvalid (发送数据有效)
   - probe1: tx_axis_tlast (发送包尾)
   - probe2: tx_axis_tdata (64-bit 发送数据)

2. **ila_rx_inst** (接收端，时钟域 rx_core_clk_0):
   - probe0: rx_axis_tvalid (接收数据有效)
   - probe1: rx_axis_tlast (接收包尾)
   - probe2: rx_axis_tdata (64-bit 接收原始数据)

3. **ila_r_cmd_inst** (解析后数据，时钟域 rx_core_clk_0):
   - probe0: rx_axis_tuser (错误标志)
   - probe1: udp_rx_out_valid (解析后数据有效)
   - probe2: udp_rx_outdata (解析后的 64-bit 载荷数据)

在 Vivado Hardware Manager 中可添加 ILA 核，触发观察信号波形。

## 常见问题

**Q: 光模块不亮，没有光输出?**
A: 检查 SFP0_TX_DISABLE 信号电平，大部分光模块需要拉低 (0) 才能发光，修改 `10G_ethernet.v` 第 18 行 `assign SFP0_TX_DISABLE = 1'b0;`

**Q: 电脑 ping 不通 FPGA?**
A: 本工程只实现了 UDP 协议，不支持 ICMP (ping)，请使用 UDP 方式测试

**Q: 接收不到数据?**
A: 检查：1) 网卡是否配置为 10G 速率；2) IP 地址和端口是否匹配；3) 防火墙是否放行；4) 使用 Wireshark 抓包确认数据是否发出

**Q: 发送数据错误或乱序?**
A: 检查时钟是否正确，gt_refclk 必须是稳定的 156.25MHz 差分时钟

## 许可证

本工程仅供学习和参考使用。

## 参考资料

- [Xilinx 10G/25G Ethernet Subsystem Product Guide (PG210)](https://www.xilinx.com/support/documentation/ip_documentation/xxv_ethernet/v4_1/pg210-25g-ethernet.pdf)
- [ZCU111 Evaluation Board User Guide (UG1271)](https://www.xilinx.com/support/documentation/boards_and_kits/zcu111/ug1271-zcu111-eval-bd.pdf)
