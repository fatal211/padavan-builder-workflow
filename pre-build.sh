#!/bin/bash
set -e

# 1. Выводим список плат Keenetic/Zyxel для контроля
find padavan-ng/trunk/configs/boards -maxdepth 2 \( -iname "*keenetic*" -o -iname "*zyxel*" -o -iname "*omni*" \)

# 2. Включаем модули NFQUEUE и multiport в конфиге ядра для Omni II
KERNEL_CFG=$(find padavan-ng/trunk/configs/boards \( -iname "*omni*2*" -o -iname "*omni*ii*" \) -exec find {} -name "kernel-*.config" \; | head -n 1)
echo "Found kernel config: $KERNEL_CFG"
if [ -n "$KERNEL_CFG" ]; then
  echo "CONFIG_NETFILTER_NETLINK=y" >> "$KERNEL_CFG"
  echo "CONFIG_NETFILTER_NETLINK_QUEUE=y" >> "$KERNEL_CFG"
  echo "CONFIG_NETFILTER_XT_TARGET_NFQUEUE=y" >> "$KERNEL_CFG"
  echo "CONFIG_NETFILTER_XT_MATCH_MULTIPORT=y" >> "$KERNEL_CFG"
  echo "CONFIG_IP_NF_QUEUE=y" >> "$KERNEL_CFG"
  echo "CONFIG_IP6_NF_QUEUE=y" >> "$KERNEL_CFG"
fi

# 3. Скачиваем последний релиз zapret и зашиваем бинарник nfqws (mipsel)
API_HOST="https://github.com"
ZAPRET_URL=$(curl -s "https://${API_HOST}/repos/bol-van/zapret/releases/latest" | grep "browser_download_url" | grep "\.tar\.gz\"" | cut -d '"' -f 4 | head -n 1)
echo "Downloading: $ZAPRET_URL"
wget -qO /tmp/zapret.tar.gz "$ZAPRET_URL"
mkdir -p /tmp/zapret_extract
tar -xzf /tmp/zapret.tar.gz -C /tmp/zapret_extract

NFQWS_BIN=$(find /tmp/zapret_extract -path "*/binaries/mipsel/nfqws" | head -n 1)
cp "$NFQWS_BIN" padavan-ng/trunk/user/shared/bin/nfqws
chmod +x padavan-ng/trunk/user/shared/bin/nfqws
