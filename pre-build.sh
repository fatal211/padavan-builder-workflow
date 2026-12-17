#!/bin/bash
set -e

# 1. Находим полный шаблон и реальную папку платы Omni II
TMPL=$(find padavan-ng/trunk/configs/templates \( -iname "*omni*2*.config" -o -iname "*omni*ii*.config" \) | head -n 1)
KERNEL_CFG=$(find padavan-ng/trunk/configs/boards \( -iname "*omni*2*" -o -iname "*omni*ii*" \) -exec find {} -name "kernel-*.config" \; | head -n 1)

BOARD_DIR=$(dirname "$KERNEL_CFG")
REAL_PRODUCT=$(basename "$BOARD_DIR")
REAL_VENDOR=$(basename "$(dirname "$BOARD_DIR")")
echo "Template: $TMPL | Real board: $REAL_VENDOR / $REAL_PRODUCT"

# 2. Собираем полный рабочий build.config: родной шаблон + точная плата + наши опции
cp "$TMPL" /tmp/merged.config
sed -i "s/^CONFIG_VENDOR=.*/CONFIG_VENDOR=$REAL_VENDOR/" /tmp/merged.config
sed -i "s/^CONFIG_PRODUCT=.*/CONFIG_PRODUCT=$REAL_PRODUCT/" /tmp/merged.config
grep "^CONFIG_FIRMWARE_INCLUDE_" build.config >> /tmp/merged.config || true
cp /tmp/merged.config build.config

# 3. Включаем модули NFQUEUE и multiport в конфиге ядра
echo "CONFIG_NETFILTER_NETLINK=y" >> "$KERNEL_CFG"
echo "CONFIG_NETFILTER_NETLINK_QUEUE=y" >> "$KERNEL_CFG"
echo "CONFIG_NETFILTER_XT_TARGET_NFQUEUE=y" >> "$KERNEL_CFG"
echo "CONFIG_NETFILTER_XT_MATCH_MULTIPORT=y" >> "$KERNEL_CFG"
echo "CONFIG_IP_NF_QUEUE=y" >> "$KERNEL_CFG"
echo "CONFIG_IP6_NF_QUEUE=y" >> "$KERNEL_CFG"

# 4. Скачиваем последний релиз zapret и зашиваем бинарник nfqws (mipsel)
API_HOST="https://github.com"
ZAPRET_URL=$(curl -s "https://${API_HOST}/repos/bol-van/zapret/releases/latest" | grep "browser_download_url" | grep "\.tar\.gz\"" | cut -d '"' -f 4 | head -n 1)
echo "Downloading: $ZAPRET_URL"
wget -qO /tmp/zapret.tar.gz "$ZAPRET_URL"
mkdir -p /tmp/zapret_extract
tar -xzf /tmp/zapret.tar.gz -C /tmp/zapret_extract

NFQWS_BIN=$(find /tmp/zapret_extract -path "*/binaries/mipsel/nfqws" | head -n 1)
cp "$NFQWS_BIN" padavan-ng/trunk/user/shared/bin/nfqws
chmod +x padavan-ng/trunk/user/shared/bin/nfqws
