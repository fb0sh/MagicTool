#!/bin/bash

# 颜色定义
GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
CYAN='\033[36m'
RESET='\033[0m'

# DNS 列表配置 (IP|说明)
DNS_LIST=(
    # --- 中国互联网大厂 (针对国内 CDN 优化最好) ---
    "223.5.5.5|AliDNS (Alibaba)"
    "223.6.6.6|AliDNS Secondary"
    "119.29.29.29|DNSPod (Tencent)"
    "180.76.76.76|Baidu DNS"
    "114.114.114.114|114DNS (Classic)"
    "114.114.115.115|114DNS Secondary"
    
    # --- 运营商与教育网 (民大校内访问最快) ---
    "101.226.4.6|Standard DNS (China Unicom)"
    "218.30.118.6|Standard DNS (China Telecom)"
    "202.38.64.1|USTC DNS (CERNET - 教育网)"
    "101.4.4.4|CSTNET (China Science Net)"
    
    # --- 安全与去广告 ---
    "94.140.14.14|AdGuard DNS (Global)"
    "185.228.168.9|CleanBrowsing"
    
    # --- 全球骨干网 (访海外工具常用) ---
    "1.1.1.1|Cloudflare"
    "8.8.8.8|Google DNS"
    "9.9.9.9|Quad9"
    "208.67.222.222|OpenDNS"
    
    # --- 亚太地区 ---
    "203.80.96.10|HKBN (Hong Kong)"
    "168.95.1.1|HiNet (Taiwan)"
    "168.126.63.1|KT DNS (Korea)"
)

echo -e "${CYAN}>>> 正在启动全面 DNS 延迟测试 (含国内大厂节点)...${RESET}\n"

declare -a results

for item in "${DNS_LIST[@]}"; do
    IFS='|' read -r ip name <<< "$item"
    
    ping_cmd="ping"
    [[ "$ip" == *":"* ]] && ping_cmd="ping6"
    
    printf " %-25s [%-15s] ... " "${name}" "${ip}"
    
    # 测速核心：发包2次，取平均值
    latency=$(LC_ALL=C $ping_cmd -c 2 -W 1 "$ip" 2>/dev/null | grep 'avg' | awk -F'/' '{print $5}')
    
    if [ -n "$latency" ]; then
        echo -e "${GREEN}${latency} ms${RESET}"
        results+=("$latency|$ip|$name")
    else
        echo -e "${RED}超时${RESET}"
    fi
done

# 排序并展示 Top 10
echo -e "\n${YELLOW}================ 🏆 测速榜单 (最推荐的前10个) ================${RESET}"
IFS=$'\n' sorted=($(printf "%s\n" "${results[@]}" | sort -n -t'|' -k1))
unset IFS

count=0
for item in "${sorted[@]}"; do
    if [ $count -lt 10 ]; then
        IFS='|' read -r lat ip name <<< "$item"
        printf "  ${GREEN}%-2d.${RESET} %-25s %-16s -> ${CYAN}%s ms${RESET}\n" "$((count+1))" "$name" "($ip)" "$lat"
        count=$((count+1))
    fi
done
echo -e "${YELLOW}==============================================================${RESET}"
