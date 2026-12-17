#!/bin/bash
set -e

# 1. Находим точную папку платы Omni II и её конфиг ядра
KERNEL_CFG=$(find padavan-ng/trunk/configs/boards \( -iname "*omni*2*" -o -iname "*omni*ii*" \) -exec find {} -name "kernel-*.config" \; | head -n 1)
echo "Found kernel config: $KERNEL_CFG"

BOARD_DIR=$(dirname "$KERNEL_CFG")
REAL_PRODUCT=$(basename "$BOARD_DIR")
REAL_VENDOR=$(basename "$(dirname "$BOARD_DIR")")
echo "Detected VENDOR=$REAL_VENDOR, PRODUCT=$REAL_PRODUCT"

# Перезаписываем VENDOR и PRODUCT в build.config на 100% точные из репозитория
sed -i "s/^CONFIG_VENDOR=.*/CONFIG_VENDOR=$REAL_VENDOR/" build.config
sed -i "s/^CONFIG_PRODUCT=.*/CONFIG_PRODUCT=$REAL_PRODUCT/" build.config
sed -i "s/^CONFIG_FIRMWARE_PRODUCT_ID=.*/CONFIG_FIRMWARE_PRODUCT_ID=\"$REAL_PRODUCT\"/" build.config

# 2. Включаем модули NFQUEUE и multiport в конфиге ядра
echo "CONFIG_NETFILTER_NETLINK=y" >> "$KERNEL_CFG"
echo "CONFIG_NETFILTER_NETLINK_QUEUE=y" >> "$KERNEL_CFG"
echo "CONFIG_NETFILTER_XT_TARGET_NFQUEUE=y" >> "$KERNEL_CFG"
echo "CONFIG_NETFILTER_XT_MATCH_MULTIPORT=y" >> "$KERNEL_CFG"
echo "CONFIG_IP_NF_QUEUE=y" >> "$KERNEL_CFG"
echo "CONFIG_IP6_NF_QUEUE=y" >> "$KERNEL_CFG"

# 3. Скачиваем последний релиз zapret и зашиваем бинарник nfqws (mipsel)
ZAPRET_URL=$(curl -s "https://github.com" | grep "browser_download_url" | grep "\.tar\.gz\"" | cut -d '"' -f 4 | head -n 1)
wget -qO /tmp/zapret.tar.gz "$ZAPRET_URL"
mkdir -p /tmp/zapret_extract
tar -xzf /tmp/zapret.tar.gz -C /tmp/zapret_extract

NFQWS_BIN=$(find /tmp/zapret_extract -path "*/binaries/mipsel/nfqws" | head -n 1)
cp "$NFQWS_BIN" padavan-ng/trunk/user/shared/bin/nfqws
chmod +x padavan-ng/trunk/user/shared/bin/nfqws
