#!/usr/bin/env python3
"""
ZCU111 10G Ethernet UDP 接收验证工具
用法: sudo python3 udp_receiver.py [--ip 192.168.5.99]
      (sudo 获取 IP 头部信息, 不加 sudo 也能收数据)
"""

import socket
import struct
import uuid
import time
import sys
import subprocess
import argparse

# ============================================================
# FPGA 配置 (与 10G_ethernet.v 中 udp_tx 参数一致)
# ============================================================
FPGA_BOARD_MAC  = "00:11:22:33:44:55"
FPGA_BOARD_IP   = "192.168.1.123"
FPGA_BOARD_PORT = 1234
FPGA_DES_MAC    = "4C:74:A7:42:4A:B1"
FPGA_DES_IP     = "192.168.5.99"
FPGA_DES_PORT   = 6000

# ADC 测试值: 64'h123456789022 = 0x0000_1234_5678_9022
ADC_TEST_VAL = 0x0000123456789022

def list_interfaces():
    """列出所有网卡及其 IP/MAC/状态"""
    ifaces = []
    try:
        out = subprocess.run(['ip', '-br', 'addr', 'show'], capture_output=True,
                             text=True, timeout=5)
        for line in out.stdout.strip().split('\n'):
            parts = line.split()
            if len(parts) < 2:
                continue
            name = parts[0]
            if name == 'lo':
                continue
            state = parts[1]
            ips = [p for p in parts[2:] if '/' in p]
            ip = ips[0].split('/')[0] if ips else '-'
            ifaces.append({'name': name, 'state': state, 'ip': ip, 'mac': '-'})
    except Exception:
        pass

    # 补充 MAC 地址
    for iface in ifaces:
        try:
            mac_file = f'/sys/class/net/{iface["name"]}/address'
            with open(mac_file) as f:
                iface['mac'] = f.read().strip().upper()
        except Exception:
            pass

    return ifaces

def get_mac(iface_name=None):
    if iface_name:
        try:
            with open(f'/sys/class/net/{iface_name}/address') as f:
                return f.read().strip().upper()
        except Exception:
            pass
    mac = uuid.getnode()
    return ':'.join(f'{(mac >> (5-i)*8) & 0xFF:02X}' for i in range(6))

def get_ip():
    """多方法获取本机 IP，兼容无外网环境"""
    try:
        out = subprocess.run(['hostname', '-I'], capture_output=True,
                             text=True, timeout=3)
        ips = out.stdout.strip().split()
        if ips:
            for ip in ips:
                if ip != '127.0.0.1' and not ip.startswith('172.'):
                    return ip
            return ips[0]
    except Exception:
        pass

    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.settimeout(2)
        s.connect(('8.8.8.8', 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        pass

    try:
        return socket.gethostbyname(socket.gethostname())
    except Exception:
        pass

    return "???"

def parse_ip_header(raw):
    if len(raw) < 20:
        return None
    vhl, dscp, tlen, ident, flg, ttl, proto, csum, src, dst = struct.unpack(
        '!BBHHHBBH4s4s', raw[:20])
    return {
        'src_ip': socket.inet_ntoa(src),
        'dst_ip': socket.inet_ntoa(dst),
        'proto':  proto,
        'tlen':   tlen,
        'ihl':   (vhl & 0x0F) * 4,
    }

def parse_udp_header(raw):
    if len(raw) < 8:
        return None
    sport, dport, ulen, csum = struct.unpack('!HHHH', raw[:8])
    return {'src_port': sport, 'dst_port': dport, 'len': ulen}

def print_banner():
    print("=" * 62)
    print("  ZCU111 10G Ethernet UDP 接收验证工具")
    print("=" * 62)

def main():
    parser = argparse.ArgumentParser(description='ZCU111 UDP 接收验证')
    parser.add_argument('--ip', type=str, default=None,
                        help=f'指定本机 IP (默认自动检测, 期望: {FPGA_DES_IP})')
    parser.add_argument('--iface', type=str, default=None,
                        help='指定网卡名 (如 eth0, enp1s0)')
    parser.add_argument('--port', type=int, default=FPGA_DES_PORT,
                        help=f'监听端口 (默认: {FPGA_DES_PORT})')
    args = parser.parse_args()

    print_banner()

    # ---- 列出所有网卡 ----
    ifaces = list_interfaces()
    if ifaces:
        print(f"\n  本机所有网卡:")
        print(f"  {'网卡名':<12} {'状态':<10} {'IP':<18} {'MAC'}")
        print(f"  {'-'*12} {'-'*10} {'-'*18} {'-'*17}")
        for iface in ifaces:
            print(f"  {iface['name']:<12} {iface['state']:<10} {iface['ip']:<18} {iface['mac']}")
    else:
        print(f"\n  (无法获取网卡列表)")

    # ---- 确定使用的网卡 ----
    if args.iface:
        my_mac = get_mac(args.iface)
        my_ip  = args.ip if args.ip else get_ip()
    else:
        my_mac = get_mac()
        my_ip  = args.ip if args.ip else get_ip()

    print(f"\n  [使用]  IP  : {my_ip}")
    print(f"  [使用]  MAC : {my_mac}")
    print(f"\n  [FPGA] 源 IP  : {FPGA_BOARD_IP}:{FPGA_BOARD_PORT}")
    print(f"  [FPGA] 目标 IP : {FPGA_DES_IP}:{FPGA_DES_PORT}")
    print(f"  [FPGA] 目标 MAC: {FPGA_DES_MAC}")

    # ---- 检查 IP ----
    print(f"\n{'='*62}")
    if my_ip == FPGA_DES_IP:
        print(f"  [OK] IP 匹配: {my_ip} == {FPGA_DES_IP}")
    elif my_ip == "???":
        print(f"  [!!] 无法自动检测 IP (直连 FPGA 无外网)")
        print(f"       请用 --ip 参数指定: sudo python3 udp_receiver.py --ip {FPGA_DES_IP} --iface eth0")
        sys.exit(1)
    else:
        print(f"  [!!] IP 不匹配: 本机 {my_ip} != FPGA 目标 {FPGA_DES_IP}")
        print(f"       -> 修改本机 IP 为 {FPGA_DES_IP}")

    # ---- 检查 MAC ----
    if FPGA_DES_MAC == "FF:FF:FF:FF:FF:FF":
        print(f"  [OK] 目标 MAC 是广播地址, 所有网卡都能收到")
    elif my_mac.upper() == FPGA_DES_MAC.upper():
        print(f"  [OK] MAC 匹配")
    else:
        print(f"  [!!] MAC 不匹配!")
        print(f"       本机 ({args.iface or '默认'}): {my_mac}")
        print(f"       FPGA 目标: {FPGA_DES_MAC}")
        print(f"       -> FPGA 发包到 {FPGA_DES_MAC}, 但网卡是 {my_mac}")
        print(f"       -> 网卡会直接丢弃! 请在 FPGA 代码中修改 DES_MAC:")
        print(f"          parameter DES_MAC = 48'h{my_mac.replace(':', '_').lower()};")
        if ifaces and len(ifaces) > 1:
            print(f"\n       提示: 本机有多个网卡, 可能用的是另一个:")
            for iface in ifaces:
                if iface['mac'] == FPGA_DES_MAC:
                    print(f"         -> {iface['name']} ({iface['mac']}) 正好匹配 FPGA!")
    print(f"{'='*62}")

    # ---- 选择模式 ----
    is_admin = False
    try:
        raw_sock = socket.socket(socket.AF_INET, socket.SOCK_RAW,
                                 socket.IPPROTO_UDP)
        raw_sock.close()
        is_admin = True
    except PermissionError:
        pass

    if is_admin:
        print(f"\n  [模式] Raw Socket (sudo, 可解析 IP 头)")
        sock = socket.socket(socket.AF_INET, socket.SOCK_RAW,
                             socket.IPPROTO_UDP)
    else:
        print(f"\n  [模式] 普通 UDP (非 sudo, 无 IP 头)")
        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

    sock.settimeout(5)

    try:
        sock.bind((my_ip, args.port))
    except Exception as e:
        print(f"\n  绑定失败: {e}")
        if my_ip == "???":
            print(f"  请用 --ip 指定 IP 后重试:")
            print(f"    sudo python3 udp_receiver.py --ip {FPGA_DES_IP}")
        else:
            print(f"  请确保本机 IP 为 {FPGA_DES_IP} 且端口 {args.port} 未被占用")
        sock.close()
        sys.exit(1)

    print(f"  正在监听 {my_ip}:{args.port} ...\n")
    print(f"  按 Ctrl+C 停止\n")

    pkt_cnt = 0
    err_cnt = 0
    t_start = time.time()

    try:
        while True:
            try:
                data, addr = sock.recvfrom(65535)
            except socket.timeout:
                now = time.time()
                if pkt_cnt == 0:
                    print(f"  [{now-t_start:6.0f}s] 超时, 未收到数据")
                    print(f"  检查: 1) FPGA 已烧录运行   2) 光纤连接   3) SFP 激光使能")
                    print(f"        4) 网卡 IP = {FPGA_DES_IP}")
                    print(f"        5) FPGA DES_MAC 是否 = 本机 MAC ({my_mac})")
                continue

            pkt_cnt += 1
            now = time.time()

            if is_admin:
                ip = parse_ip_header(data)
                if ip is None:
                    continue
                udp = parse_udp_header(data[ip['ihl']:])
                payload = data[ip['ihl'] + 8:]
                src_ip, dst_ip = ip['src_ip'], ip['dst_ip']
            else:
                udp = {'src_port': -1, 'dst_port': -1, 'len': len(data)}
                payload = data
                src_ip = addr[0] if addr else '?'
                dst_ip = '?'

            print(f"\n{'─'*62}")
            print(f"  [#{pkt_cnt:4d}]  {now-t_start:6.1f}s  |  {len(data):5d} 字节")
            if is_admin:
                print(f"  IP   : {src_ip}:{udp['src_port']} -> "
                      f"{dst_ip}:{udp['dst_port']}")
                print(f"  UDP  : len={udp['len']}, payload={len(payload)}")

            errs = 0

            if is_admin and src_ip != FPGA_BOARD_IP:
                print(f"  [!!] 源 IP 错误: 期望 {FPGA_BOARD_IP}, 实际 {src_ip}")
                errs += 1

            if is_admin and dst_ip != FPGA_DES_IP:
                print(f"  [!!] 目标 IP 错误: 期望 {FPGA_DES_IP}, 实际 {dst_ip}")
                errs += 1

            if len(payload) != 128:
                print(f"  [!!] Payload 长度: 期望 128, 实际 {len(payload)}")
                errs += 1
                err_cnt += errs
                continue

            try:
                adc = struct.unpack('>16Q', payload)
            except struct.error:
                print(f"  [!!] 无法解析 payload")
                err_cnt += 1
                continue

            adc_errs = 0
            for i, v in enumerate(adc):
                if v != ADC_TEST_VAL:
                    if adc_errs == 0:
                        print(f"  ADC 数据异常:")
                    print(f"    CH{i+1:2d}: 0x{v:016X}  (期望 0x{ADC_TEST_VAL:016X})")
                    adc_errs += 1

            if adc_errs == 0:
                print(f"  [OK] ADC 数据全部正确 (16ch x 64bit)")
                print(f"        示例: 0x{adc[0]:016X}")
            else:
                errs += adc_errs

            err_cnt += errs

            if pkt_cnt >= 10:
                rate = pkt_cnt / (now - t_start)
                print(f"  -- 速率: {rate:.1f} pps  |  包: {pkt_cnt}  |  错误: {err_cnt}")

    except KeyboardInterrupt:
        pass
    finally:
        sock.close()

    elapsed = time.time() - t_start
    print(f"\n{'='*62}")
    print(f"  接收完成")
    print(f"  总包数: {pkt_cnt}  |  错误: {err_cnt}  |  {elapsed:.1f}s")
    if elapsed > 0 and pkt_cnt > 0:
        print(f"  平均速率: {pkt_cnt/elapsed:.1f} pps")
    print(f"{'='*62}")

if __name__ == '__main__':
    main()