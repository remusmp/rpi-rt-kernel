#!/bin/bash

cd /rpi-kernel/linux/
make INSTALL_MOD_PATH=/raspios/mnt/disk modules_install
make INSTALL_DTBS_PATH=/raspios/mnt/boot/firmware dtbs_install
cd -


if [ "$ARCH" = "arm64" ]; then
    echo "arm_64bit=1" >> /raspios/config.txt
    cp /rpi-kernel/linux/arch/arm64/boot/Image.gz /raspios/mnt/boot/firmware/$KERNEL\_rt.img
    cp /rpi-kernel/linux/arch/arm64/boot/dts/broadcom/*.dtb /raspios/mnt/boot/firmware/
    cp /rpi-kernel/linux/arch/arm64/boot/dts/overlays/*.dtb* /raspios/mnt/boot/firmware/overlays/
    cp /rpi-kernel/linux/arch/arm64/boot/dts/overlays/README /raspios/mnt/boot/firmware/overlays/
elif [ "$ARCH" = "arm" ]; then
    echo "arm_64bit=0" >> /raspios/config.txt
    cp /rpi-kernel/linux/arch/arm/boot/zImage /raspios/mnt/boot/firmware/$KERNEL\_rt.img
    cp /rpi-kernel/linux/arch/arm/boot/dts/broadcom/*.dtb /raspios/mnt/boot/firmware/
    cp /rpi-kernel/linux/arch/arm/boot/dts/overlays/*.dtb* /raspios/mnt/boot/firmware/overlays/
    cp /rpi-kernel/linux/arch/arm/boot/dts/overlays/README /raspios/mnt/boot/firmware/overlays/
fi

# Redundant files…
rm -r /raspios/mnt/boot/firmware/broadcom

KERNEL_VERSION=$(ls -1 /raspios/mnt/disk/lib/modules)
TARGET_DIR="/raspios/kernel_zips"
MODULES_ZIP="modules.${KERNEL_VERSION}.zip"
BOOT_ZIP="boot.${KERNEL_VERSION}.zip"
sed -zne "/[ \n\t]./{q1;}" <<< "$KERNEL_VERSION" || ( echo "Strange modules folder name?!" && exit 1)

mkdir -p "${TARGET_DIR}"
cd /raspios/mnt/disk
zip --symlinks -r "${TARGET_DIR}/${MODULES_ZIP}" *
cd /raspios/mnt/boot/firmware
zip --symlinks -r "${TARGET_DIR}/${BOOT_ZIP}" *

echo "Done.

1. Unzip '${BOOT_ZIP}' on / (rootfs-partition) and '${MODULES_ZIP}' on /boot/firmware (boot-partition)
2. Update boot/config.txt with kernel=${KERNEL}_rt.img
"
