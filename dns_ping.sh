#!/bin/bash

# 颜色定义
GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
CYAN='\033[36m'
RESET='\033[0m'

# 完整的 DNS 列表配置
DNS_LIST=(
    "94.140.14.14|AdGuard DNS (Default)"
    "94.140.15.15|AdGuard DNS (Family)"
    "1.1.1.2|Cloudflare (Malware)"
    "9.9.9.9|Quad9 (Malware)"
    "194.242.2.2|Mullvad DNS (Privacy)"
    "185.228.168.9|CleanBrowsing"
    "1.1.1.1|Cloudflare (IPv4-P)"
    "1.0.0.1|Cloudflare (IPv4-S)"
    "8.8.8.8|Google DNS (IPv4-P)"
    "8.8.4.4|Google (IPv4-S)"
    "76.76.2.0|Control D (Unfiltered)"
    "208.67.222.222|OpenDNS"
    "4.2.2.1|Level3 (US)"
    "4.2.2.2|Level3 Secondary"
    "156.154.70.1|Neustar UltraDNS"
    "203.80.96.10|HKBN (Hong Kong)"
    "203.80.96.9|HKBN Secondary"
    "101.101.101.101|Quad101 (Taiwan)"
    "168.95.1.1|HiNet (Taiwan)"
    "168.126.63.1|KT DNS (Korea)"
    "84.200.69.80|DNS.WATCH"
    "77.88.8.8|Yandex.DNS"
    "2606:4700:4700::1111|Cloudflare (IPv6-P)"
    "2606:4700:4700::1001|Cloudflare (IPv6-S)"
    "2001:4860:4860::8888|Google (IPv6-P)"
    "2001:4860:4860::8844|Google (IPv6-S)"
    "2620:119:35::35|OpenDNS (IPv6)"
    "2a10:50c0::ad1:ff|AdGuard (IPv6-Ad)"
    "2620:fe::fe|Quad9 (IPv6-Sec)"
)

echo -e "${CYAN}>>> 正在对所有 DNS (共 ${#DNS_LIST[@]} 个) 进行深度延迟测试...${RESET}\n"

declare -a results

for item in "${DNS_LIST[@]}"; do
    IFS='|' read -r ip name <<< "$item"
    
    # 检查是否为 IPv6
    ping_cmd="ping"
    if [[ "$ip" == *":"* ]]; then
        ping_cmd="ping6"
        # 如果系统没启用 IPv6 则跳过
        if ! ping6 -c 1 ::1 &>/dev/null && ! ping -6 -c 1 ::1 &>/dev/null; then continue; fi
    fi
    
    printf " %-28s [%-18s] ... " "${name}" "${ip}"
    
    # 测速核心
    latency=$(LC_ALL=C $ping_cmd -c 2 -W 1 "$ip" 2>/dev/null | grep 'avg' | awk -F'/' '{print $5}')
    
    if [ -n "$latency" ]; then
        echo -e "${GREEN}${latency} ms${RESET}"
        results+=("$latency|$ip|$name")
    else
        echo -e "${RED}超时${RESET}"
    fi
done

# 排序并展示 Top 15 最快的
echo -e "\n${YELLOW}================ 🏆 测速榜单 (Top 15) ================${RESET}"
IFS=$'\n' sorted=($(printf "%s\n" "${results[@]}" | sort -n -t'|' -k1))
unset IFS

count=0
for item in "${sorted[@]}"; do
    if [ $count -lt 15 ]; then
        IFS='|' read -r lat ip name <<< "$item"
        printf "  ${GREEN}%-2d.${RESET} %-28s %-20s -> ${CYAN}%s ms${RESET}\n" "$((count+1))" "$name" "($ip)" "$lat"
        count=$((count+1))
    fi
done
echo -e "${YELLOW}======================================================${RESET}"
