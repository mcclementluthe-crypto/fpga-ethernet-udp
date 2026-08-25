# =========================================================================
# 1. 高速收发器 (GT) 参考时钟约束 (156.25MHz, 由板载 Si5382 提供)
# =========================================================================
create_clock -period 6.400 [get_ports gt_refclk_p]
set_property PACKAGE_PIN Y31 [get_ports gt_refclk_p]
set_property PACKAGE_PIN Y32 [get_ports gt_refclk_n]

# =========================================================================
# 2. 慢速系统控制时钟约束 (LVDS 差分输入)
# =========================================================================
# 补充：这里假设差分晶振为 100MHz (10.000ns)，请根据硬件手册实际频率调整
create_clock -period 10.000 [get_ports dclk_p]
set_property PACKAGE_PIN AM15 [get_ports dclk_p]
set_property PACKAGE_PIN AN15 [get_ports dclk_n]
set_property IOSTANDARD LVDS [get_ports dclk_p]
set_property IOSTANDARD LVDS [get_ports dclk_n]

# =========================================================================
# 3. 系统全局复位约束
# =========================================================================
set_property PACKAGE_PIN AW4   [get_ports sys_reset]
set_property IOSTANDARD LVCMOS18 [get_ports sys_reset]

# =========================================================================
# 4. SFP 激光器使能约束 (必须拉低，否则光模块不发光)
# =========================================================================
set_property PACKAGE_PIN G12 [get_ports SFP0_TX_DISABLE]
set_property IOSTANDARD LVCMOS12 [get_ports SFP0_TX_DISABLE]

# =========================================================================
# 5. 高速收发器数据引脚约束 (ZCU111 SFP0 / Bank 128 Channel 0)
# =========================================================================
# 注：GT 引脚属于专用的模拟引脚，不需要定义 IOSTANDARD
set_property PACKAGE_PIN AA38 [get_ports {gt_rxp_in[0]}]
set_property PACKAGE_PIN AA39 [get_ports {gt_rxn_in[0]}]
set_property PACKAGE_PIN Y35  [get_ports {gt_txp_out[0]}]
set_property PACKAGE_PIN Y36  [get_ports {gt_txn_out[0]}]