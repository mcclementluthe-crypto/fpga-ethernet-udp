# ZCU111 10G SFP+ UDP 以太网传输工程

基于 Xilinx ZCU111 (Zynq UltraScale+ RFSoC) 评估板的 10G 以太网 SFP+ 光口 UDP 数据传输 FPGA 设计，包含完整的 FPGA 工程和上位机 Python 测试代码。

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
- **配套工具**: 提供 Python 发送/接收测试脚本

## 目录结构

```
fpga-ethernet-udp/
├── FPGA_Code/                    # FPGA 工程目录
│   └── project/
│       ├── project.xpr           # Vivado 工程主文件
│       ├── project.srcs/
│       │   ├── sources_1/new/
│       │   │   ├── 10G_ethernet.v  # 顶层模块
│       │   │   ├── udp_tx.v        # UDP 发送模块 (FPGA -> PC)
│       │   │   └── udp_rx.v        # UDP 接收模块 (PC -> FPGA)
│       │   ├── constrs_1/new/
│       │   │   └── xdc.xdc         # 引脚约束文件
│       │   └── sources_1/ip/       # IP 核配置文件
│       │       ├── ila_0/          # ILA 在线逻辑分析仪
│       │       ├── vio_0/          # VIO 虚拟输入输出
│       │       └── xxv_ethernet_0/ # 10G/25G Ethernet Subsystem
│       ├── project.runs/
│       │   └── impl_1/
│       │       ├── _10G_ethernet.bit  # 编译生成的比特流文件
│       │       └── _10G_ethernet.ltx  # ILA 调试探针文件
│       └── ip_patch/              # 国产 FPGA IP 补丁脚本 (如适用)
│
├── Host_Pc_Code/                 # 上位机测试代码目录
│   ├── udp_send_test.v           # UDP 发送测试脚本 (Python)
│   └── udp_recv_test.v           # UDP 接收验证脚本 (Python)
│
├── .gitignore                    # Git 忽略文件配置
└── README.md                     # 本说明文档
```

### 目录详细说明

| 目录/文件 | 说明 |
|-----------|------|
| `FPGA_Code/project/` | Vivado 工程根目录，所有 FPGA 设计文件都在此 |
| `FPGA_Code/project/project.xpr` | Vivado 工程文件，双击即可在 Vivado 中打开 |
| `FPGA_Code/project/project.srcs/sources_1/new/` | 用户自定义 RTL 源代码目录 |
| `10G_ethernet.v` | 顶层模块，例化 Ethernet IP、UDP 模块和 ILA |
| `udp_tx.v` | UDP 发送模块，封装 16 路 ADC 数据为 UDP 包发送到 PC |
| `udp_rx.v` | UDP 接收模块，解析 PC 发来的 UDP 包并校验地址/端口 |
| `xdc.xdc` | 物理引脚约束和时钟约束，适配 ZCU111 板卡 |
| `project.runs/impl_1/*.bit` | 已编译好的比特流文件，可直接下载使用 |
| `Host_Pc_Code/` | 上位机 Python 测试代码 |
| `udp_send_test.v` | 发送测试脚本，向 FPGA 发送 3 组测试数据各 1000 包 |
| `udp_recv_test.v` | 接收验证脚本，接收 FPGA 回传的 ADC 数据并校验正确性 |

> **注意**: 上位机脚本扩展名虽为 `.v`，但实际是 Python 3 源代码，可直接用 `python3` 运行。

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

### 2. UDP 发送模块 `udp_tx` (FPGA → PC)

实现 UDP 数据包的封装与发送，支持 16 路 64-bit 数据输入，自动完成以太网帧头、IP 头、UDP 头的封装和校验和计算。

**功能特点**:
- 状态机控制：IDLE → CHECKSUM → HEADER → DATA
- 自动计算 IP 首部校验和
- 支持背压处理 (AXI-Stream tready 反压)
- 数据包长度：156 字节 (含帧头)，UDP 载荷 128 字节 (16×64bit)
- 内置端序转换 (小端 ↔ 网络大端)
- 持续发送测试数据 `0x123456789022`

### 3. UDP 接收模块 `udp_rx` (PC → FPGA)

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

默认网络参数可在 `FPGA_Code/project/project.srcs/sources_1/new/` 下的 `10G_ethernet.v`、`udp_tx.v`、`udp_rx.v` 中通过 parameter 修改：

| 参数 | 默认值 | 说明 |
|------|--------|------|
| BOARD_MAC | 00:11:22:33:44:55 | FPGA 板卡 MAC 地址 |
| BOARD_IP | 192.168.5.100 | FPGA 板卡 IP 地址 |
| BOARD_PORT | 1234 | FPGA UDP 监听端口 |
| DES_MAC | 4c:74:a7:42:4a:b1 | 上位机 (PC) MAC 地址 |
| DES_IP | 192.168.5.99 | 上位机 (PC) IP 地址 |
| DES_PORT | 6000 | 上位机 (PC) UDP 端口 |

> **重要**: 首次使用时，请务必修改 `DES_MAC` 为你电脑 10G 网卡的实际 MAC 地址，否则 FPGA 发出的数据包会被网卡直接丢弃！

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

## 上位机测试代码使用说明

### 环境要求

- 操作系统: Linux (推荐 Ubuntu 20.04/22.04)，Windows 也可运行但部分功能受限
- Python 版本: Python 3.6+
- 无第三方依赖，仅使用 Python 标准库 (`socket`, `struct`, `argparse` 等)

---

### 测试流程

#### 第一步: 配置网卡 IP 地址

将电脑 10G 网卡的 IP 地址设置为 `192.168.5.99`，子网掩码 `255.255.255.0`。

Linux 示例:
```bash
# 假设网卡名为 enp1s0 (请用 ip a 查看实际网卡名)
sudo ip addr add 192.168.5.99/24 dev enp1s0
sudo ip link set enp1s0 up
```

#### 第二步: 添加静态 ARP 条目

由于 FPGA 不响应 ARP 请求，需要手动添加静态 ARP：

```bash
sudo arp -s 192.168.5.100 00:11:22:33:44:55
```

验证 ARP 是否添加成功:
```bash
arp -n
# 应能看到 192.168.5.100 对应的 PERM 静态条目
```

#### 第三步: 运行接收脚本 (接收 FPGA 数据)

打开第一个终端，运行 UDP 接收验证脚本：

```bash
cd Host_Pc_Code
sudo python3 udp_recv_test.v
```

**参数说明**:
```bash
# 查看帮助
python3 udp_recv_test.v --help

# 指定网卡 IP 和网卡名
sudo python3 udp_recv_test.v --ip 192.168.5.99 --iface enp1s0

# 指定监听端口 (默认 6000)
sudo python3 udp_recv_test.v --port 6000
```

**使用 sudo 的原因**: 使用原始套接字 (Raw Socket) 解析 IP 头需要 root 权限；不加 sudo 也能收数据，但无法校验 IP 地址。

**脚本功能**:
- 自动列出本机所有网卡和 IP/MAC
- 自动检测 IP 和 MAC 是否与 FPGA 配置匹配
- 若 MAC 不匹配，会提示你需要修改 FPGA 代码中的 DES_MAC 参数
- 实时显示接收到的包序号、时间、长度
- 自动校验 16 路 ADC 数据是否为预期的测试值 `0x123456789022`
- 统计接收速率 (pps) 和错误包数
- 超时未收到数据时给出排查建议

正常输出示例:
```
==============================================================
  ZCU111 10G Ethernet UDP 接收验证工具
==============================================================

  本机所有网卡:
  网卡名         状态       IP                 MAC
  ------------ ---------- ------------------ -----------------
  enp1s0       UP         192.168.5.99       4C:74:A7:42:4A:B1
  ...

  [使用]  IP  : 192.168.5.99
  [使用]  MAC : 4C:74:A7:42:4A:B1

  [FPGA] 源 IP  : 192.168.5.100:1234
  [FPGA] 目标 IP : 192.168.5.99:6000
  [FPGA] 目标 MAC: 4C:74:A7:42:4A:B1

==============================================================
  [OK] IP 匹配: 192.168.5.99 == 192.168.5.99
  [OK] MAC 匹配
==============================================================

  [模式] Raw Socket (sudo, 可解析 IP 头)
  正在监听 192.168.5.99:6000 ...

  按 Ctrl+C 停止

──────────────────────────────────────────────────────────────
  [   1]     0.4s  |    156  字节
  IP   : 192.168.5.100:1234 -> 192.168.5.99:6000
  UDP  : len=136, payload=128
  [OK] ADC 数据全部正确 (16ch x 64bit)
        示例: 0x0000123456789022
```

#### 第四步: 运行发送脚本 (向 FPGA 发送数据)

打开第二个终端，运行 UDP 发送测试脚本：

```bash
cd Host_Pc_Code
python3 udp_send_test.v
```

> 发送脚本不需要 sudo 权限。

**脚本功能**:
- 自动绑定本地 IP `192.168.5.99` 和端口 `6000`
- 分三个阶段发送测试数据：
  - 阶段 1: 发送 1000 个 `0x1111111111111111`
  - 阶段 2: 发送 1000 个 `0x1111111111111122`
  - 阶段 3: 发送 1000 个 `0x1231234321156781`
- 每包间隔 1ms，可通过修改脚本中的 `time.sleep(0.001)` 调整发送速率
- 支持 Ctrl+C 中断

正常输出示例:
```
==================================================
  10G Ethernet UDP 64-bit 三段式顺序发送测试
==================================================
[OK] 成功绑定本地发送端口: 192.168.5.99:6000
[OK] 目标 FPGA: 192.168.5.100:1234
--------------------------------------------------
开始发送数据... (按 Ctrl+C 可提前停止)

[*] 阶段 1: 正在发送 1000 个 0x1111111111111111 ...
 -> [完成] 阶段 1 发送完毕！

[*] 阶段 2: 正在发送 1000 个 0x1111111111111122 ...
 -> [完成] 阶段 2 发送完毕！

[*] 阶段 3: 正在发送 1000 个 0x1231234321156781 ...
 -> [完成] 阶段 3 发送完毕！

==================================================
所有测试任务结束，关闭连接。
==================================================
```

同时在第一个终端 (接收脚本) 中可以看到 FPGA 回传的数据。

---

### 一键测试命令

如果一切配置正确，可使用以下命令快速启动测试：

```bash
# 1. 添加 ARP
sudo arp -s 192.168.5.100 00:11:22:33:44:55

# 2. (终端1) 启动接收
sudo python3 Host_Pc_Code/udp_recv_test.v

# 3. (终端2) 启动发送
python3 Host_Pc_Code/udp_send_test.v
```

## FPGA 端使用说明

### 环境要求

- Xilinx Vivado 2020.1 或更高版本 (建议 2022.1+)
- Xilinx ZCU111 评估板
- SFP+ 光模块 (10GBASE-SR/LR) 或 SFP+ DAC 直连电缆
- 支持 10G 以太网的网卡 (如 Intel X520/X550、Mellanox ConnectX-3/4/5)
- 光纤或 DAC 直连网线

### 快速开始

1. **打开工程**
   - 启动 Vivado，点击 `Open Project`
   - 选择 `FPGA_Code/project/project.xpr` 文件打开工程

2. **修改网络参数 (必须)**
   - 根据你的电脑网卡 MAC 地址，修改 `udp_tx.v` 中的 `DES_MAC` 参数
   - 如有需要，修改 `udp_rx.v` 中的其他 `BOARD_*` 和 `DES_*` 参数
   - 重新综合与实现

3. **生成比特流 (如已有 bit 文件可跳过)**
   - 点击 `Generate Bitstream` 编译工程
   - 编译完成后比特流位于 `FPGA_Code/project/project.runs/impl_1/_10G_ethernet.bit`

4. **下载到 FPGA**
   - 连接 ZCU111 调试器 (USB-JTAG)
   - 给开发板上电
   - 在 Vivado 中点击 `Open Target` → `Auto Connect`
   - 右键点击 FPGA 器件，选择 `Program Device`
   - 选择比特流文件和 ltx 探针文件进行下载

5. **连接网络**
   - 将 SFP+ 光模块/DAC 插入 ZCU111 的 SFP0 接口
   - 另一端连接到电脑的 10G 网卡

6. **按照上位机测试流程进行测试**

### 注意事项

- **SFP_TX_DISABLE 信号**: 代码中默认设置为 `1'b1`，大部分光模块需要改为 `1'b0` 才能点亮激光器，请根据实际光模块手册调整 `10G_ethernet.v` 中对应位置
- **时钟频率**: 确保 dclk 输入为 100MHz，gt_refclk 为 156.25MHz
- **MAC 地址**: 首次使用必须修改为你电脑网卡的实际 MAC 地址，否则无法收到数据
- **防火墙设置**: 确保电脑防火墙允许 UDP 端口 1234 和 6000 的通信
- **网卡速率**: 确认网卡协商为 10G 速率，可使用 `ethtool enp1s0` 查看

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
A: 检查 SFP0_TX_DISABLE 信号电平，大部分光模块需要拉低 (0) 才能发光，修改 `10G_ethernet.v` 中 `assign SFP0_TX_DISABLE = 1'b0;`

**Q: 电脑 ping 不通 FPGA?**
A: 本工程只实现了 UDP 协议，不支持 ICMP (ping)，请使用 UDP 方式测试

**Q: 接收脚本一直显示超时，收不到数据?**
A: 按以下顺序排查:
1. FPGA 是否已烧录程序且正常运行
2. 光纤/DAC 线缆是否插好，光模块灯是否亮
3. SFP_TX_DISABLE 是否正确设置为 0
4. 网卡 IP 是否为 192.168.5.99
5. **重点检查**: FPGA 代码中的 DES_MAC 是否为本机网卡 MAC 地址
6. 静态 ARP 是否正确添加: `arp -n` 查看
7. 用 Wireshark 抓包确认是否有数据包从 FPGA 发出

**Q: 收到数据但提示 MAC 不匹配?**
A: 接收脚本会提示你正确的 MAC 值，将该值填入 `udp_tx.v` 的 `DES_MAC` 参数，重新编译烧录 FPGA 即可。

**Q: 发送数据错误或乱序?**
A: 检查时钟是否正确，gt_refclk 必须是稳定的 156.25MHz 差分时钟

**Q: Windows 系统能运行测试脚本吗?**
A: 可以，但部分功能受限:
- `udp_send_test.v` 可正常运行
- `udp_recv_test.v` 无法使用 Raw Socket 模式 (无 sudo 概念)，只能以普通 UDP 模式接收数据，无法解析 IP 头和校验 IP 地址
- ARP 命令在 Windows 下为: `arp -s 192.168.5.100 00-11-22-33-44-55`

## 许可证

本工程仅供学习和参考使用。

## 参考资料

- [Xilinx 10G/25G Ethernet Subsystem Product Guide (PG210)](https://www.xilinx.com/support/documentation/ip_documentation/xxv_ethernet/v4_1/pg210-25g-ethernet.pdf)
- [ZCU111 Evaluation Board User Guide (UG1271)](https://www.xilinx.com/support/documentation/boards_and_kits/zcu111/ug1271-zcu111-eval-bd.pdf)
