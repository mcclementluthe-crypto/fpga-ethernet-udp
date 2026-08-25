#!/usr/bin/env python3
import socket
import struct
import time

# ============================================================
# 参数配置 (必须与 FPGA 的 udp_rx 参数绝对对应)
# ============================================================
# 电脑端 (发送方) 的配置 -> 对应 FPGA 的 DES_IP 和 DES_PORT
PC_IP   = "192.168.5.99"
PC_PORT = 6000

# FPGA端 (接收方) 的配置 -> 对应 FPGA 的 BOARD_IP 和 BOARD_PORT
FPGA_IP   = "192.168.5.100"
FPGA_PORT = 1234

# 定义要发送的三个 64-bit (8字节) 数据
DATA_1 = 0x1111111111111111
DATA_2 = 0x1111111111111122
DATA_3 = 0x1231234321156781

def main():
    print("=" * 50)
    print("  10G Ethernet UDP 64-bit 三段式顺序发送测试")
    print("=" * 50)

    # 1. 创建 UDP Socket
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

    # 2. 绑定本地 IP 和端口 (极其关键！)
    try:
        sock.bind((PC_IP, PC_PORT))
        print(f"[OK] 成功绑定本地发送端口: {PC_IP}:{PC_PORT}")
    except OSError as e:
        print(f"[!!] 绑定失败: {e}")
        print(f"     请确认本电脑光口 IP 已设置为 {PC_IP}，且端口 {PC_PORT} 未被占用。")
        return
    
    print(f"[OK] 目标 FPGA: {FPGA_IP}:{FPGA_PORT}")
    print("-" * 50)
    print("开始发送数据... (按 Ctrl+C 可提前停止)")

    try:
        # ==========================================
        # 阶段 1：发送 1000 个 DATA_1
        # ==========================================
        payload1 = struct.pack('>Q', DATA_1)
        print(f"\n[*] 阶段 1: 正在发送 1000 个 0x{DATA_1:016X} ...")
        for i in range(1000):
            sock.sendto(payload1, (FPGA_IP, FPGA_PORT))
            time.sleep(0.001)  # 延时 1 毫秒
        print(" -> [完成] 阶段 1 发送完毕！")

        # ==========================================
        # 阶段 2：发送 1000 个 DATA_2
        # ==========================================
        payload2 = struct.pack('>Q', DATA_2)
        print(f"\n[*] 阶段 2: 正在发送 1000 个 0x{DATA_2:016X} ...")
        for i in range(1000):
            sock.sendto(payload2, (FPGA_IP, FPGA_PORT))
            time.sleep(0.001)
        print(" -> [完成] 阶段 2 发送完毕！")

        # ==========================================
        # 阶段 3：发送 1000 个 DATA_3
        # ==========================================
        payload3 = struct.pack('>Q', DATA_3)
        print(f"\n[*] 阶段 3: 正在发送 1000 个 0x{DATA_3:016X} ...")
        for i in range(1000):
            sock.sendto(payload3, (FPGA_IP, FPGA_PORT))
            time.sleep(0.001)
        print(" -> [完成] 阶段 3 发送完毕！")

    except KeyboardInterrupt:
        print("\n" + "=" * 50)
        print("测试被手动中断。")
    finally:
        print("\n" + "=" * 50)
        print("所有测试任务结束，关闭连接。")
        print("=" * 50)
        sock.close()

if __name__ == '__main__':
    main()