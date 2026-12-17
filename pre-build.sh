#!/bin/bash
set -e

# 1. Включаем модули NFQUEUE и multiport в конфиге ядра для KN-OMNI2
KERNEL_CFG=$(find trunk/configs/boards -iname "*OMNI2*" -exec find {} -name "kernel-*.config" \; | head -n 1)
if [ -n "$KERNEL_CFG" ]; then
  echo "CONFIG_NETFILTER_NETLINK=y" >> "$KERNEL_CFG"
  echo "CONFIG_NETFILTER_NETLINK_QUEUE=y" >> "$KERNEL_CFG"
  echo "CONFIG_NETFILTER_XT_TARGET_NFQUEUE=y" >> "$KERNEL_CFG"
  echo "CONFIG_NETFILTER_XT_MATCH_MULTIPORT=y" >> "$KERNEL_CFG"
  echo "CONFIG_IP_NF_QUEUE=y" >> "$KERNEL_CFG"
  echo "CONFIG_IP6_NF_QUEUE=y" >> "$KERNEL_CFG"
fi

# 2. Скачиваем последний релиз zapret и копируем бинарник nfqws (mipsel) в прошивку
ZAPRET_URL=$(curl -s https://github.com | grep "browser_download_url.*tar.gz" | cut -d '"' -f 4 | head -n 1)
wget -qO /tmp/zapret.tar.gz "$ZAPRET_URL"
mkdir -p /tmp/zapret_extract
tar -xzf /tmp/zapret.tar.gz -C /tmp/zapret_extract

NFQWS_BIN=$(find /tmp/zapret_extract -path "*/binaries/mipsel/nfqws" | head -n 1)
cp "$NFQWS_BIN" trunk/user/shared/bin/nfqws
chmod +x trunk/user/shared/bin/nfqws
