#!/bin/sh
set -e

KERNEL_VERSION="6.18.16"
KERNEL_MAJOR="6"
OUTPUT_DIR="/output"
PATCHES_DIR="/build/patches"
DTB_DIR="${OUTPUT_DIR}/dtbs"

echo "==> Downloading kernel source ${KERNEL_VERSION}..."
wget -q --show-progress \
    https://cdn.kernel.org/pub/linux/kernel/v${KERNEL_MAJOR}.x/linux-${KERNEL_VERSION}.tar.xz

echo "==> Extracting..."
tar -xf linux-${KERNEL_VERSION}.tar.xz
cd linux-${KERNEL_VERSION}

echo "==> Copying base config..."
cp /build/.config .config

echo "==> Applying patches..."
if ls ${PATCHES_DIR}/*.patch 1>/dev/null 2>&1; then
    for patch in $(ls ${PATCHES_DIR}/*.patch | sort); do
        echo "    Applying: $(basename $patch)"
        ./scripts/config --file .config $(grep "^+CONFIG" $patch | sed 's/^+/--enable /' | sed 's/=y//' | tr '\n' ' ')
        echo "    Done: $(basename $patch)"
    done
else
    echo "    No patches found, skipping."
fi

echo "==> Updating config..."
make olddefconfig

echo "==> Starting kernel build..."
make -j$(nproc) zImage dtbs modules > ${OUTPUT_DIR}/build1.log 2>&1

echo "==> Installing modules..."
make INSTALL_MOD_PATH=${OUTPUT_DIR} modules_install > ${OUTPUT_DIR}/build2.log 2>&1

echo "==> Copying kernel..."
cp arch/arm/boot/zImage ${OUTPUT_DIR}/vmlinuz-${KERNEL_VERSION}-sun8i

echo "==> Copying DTBs..."
mkdir -p ${DTB_DIR}
for dtb in \
    sun8i-h2-plus-bananapi-m2-zero \
    sun8i-h2-plus-orangepi-r1 \
    sun8i-h2-plus-orangepi-zero \
    sun8i-h3-bananapi-m2-plus \
    sun8i-h3-bananapi-m2-plus-v1.2 \
    sun8i-h3-beelink-x2 \
    sun8i-h3-libretech-all-h3-cc \
    sun8i-h3-nanopi-m1 \
    sun8i-h3-nanopi-m1-plus \
    sun8i-h3-nanopi-neo \
    sun8i-h3-nanopi-neo-air \
    sun8i-h3-orangepi-2 \
    sun8i-h3-orangepi-lite \
    sun8i-h3-orangepi-one \
    sun8i-h3-orangepi-pc \
    sun8i-h3-orangepi-pc-plus \
    sun8i-h3-orangepi-plus \
    sun8i-h3-orangepi-plus2e \
    sun8i-h3-orangepi-zero-plus2 \
    sun8i-h3-zeropi \
    sun7i-a20-bananapi \
    sun7i-a20-bananapi-m1-plus \
    sun7i-a20-orangepi \
    sun7i-a20-orangepi-mini; do
    if [ -f arch/arm/boot/dts/allwinner/${dtb}.dtb ]; then
        cp arch/arm/boot/dts/allwinner/${dtb}.dtb ${DTB_DIR}/
        echo "    Copied: ${dtb}.dtb"
    else
        echo "    Not found: ${dtb}.dtb"
    fi
done

echo ""
echo "==> Build complete! Files in ${OUTPUT_DIR}:"
ls -lh ${OUTPUT_DIR}/
echo ""
echo "==> DTBs:"
ls -lh ${DTB_DIR}/
