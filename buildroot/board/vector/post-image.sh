#!/bin/sh
# Build the Android boot image and, optionally, the dev OTA.
# Runs after Buildroot has built the rootfs and kernel images.
set -eu

BOARD_DIR=$(dirname "$0")
BINARIES_DIR=${BINARIES_DIR:?}
BR2_EXTERNAL_WIREOS_PATH=${BR2_EXTERNAL_WIREOS_PATH:?}
WIREOS_SRC=$(cd "$BR2_EXTERNAL_WIREOS_PATH/../wire-os" && pwd)

KERNEL_CMDLINE="console=ttyMSM0,115200n8 loglevel=4 ro androidboot.hardware=qcom androidboot.bootdevice=7824900.sdhci ehci-hcd.park=3 msm_rtb.filter=0x37 lpm_levels.sleep_disabled=1 mem=511M firmware_class.path=/lib/firmware/image watchdog_v2.enable=0 kgsl.mmutype=iommu"

# --- boot image (unsigned; the OTA step dev-signs it) -------------------
"$HOST_DIR/bin/mkbootimg" \
	--kernel "$BINARIES_DIR/zImage.apq8009-robot-anki-vector" \
	--ramdisk /dev/null \
	--cmdline "$KERNEL_CMDLINE" \
	--pagesize 2048 \
	--base 0x81C00000 \
	--ramdisk_offset 0x0 \
	--output "$BINARIES_DIR/apq8009-robot-boot.img.nonsecure"
cp "$BINARIES_DIR/apq8009-robot-boot.img.nonsecure" "$BINARIES_DIR/apq8009-robot-boot.img"

# --- sparse system image for the OTA ------------------------------------
# wire-os/ota/Makefile expects apq8009-robot-sysfs.ext4 (sparse) and
# derives the raw image with simg2img; it also expects the .ota version
# from an os-version file under the Yocto deploy dir. Feed it ours.
"$HOST_DIR/bin/img2simg" \
	"$BINARIES_DIR/rootfs.ext4" \
	"$BINARIES_DIR/apq8009-robot-sysfs.ext4"

if [ "${VECTOR_OTA:-1}" != "1" ]; then
	echo "VECTOR_OTA=0: skipping .ota packaging"
	exit 0
fi

# --- dev OTA via the unchanged wire-os/ota/Makefile ---------------------
OTA_IMG_DIR="$BINARIES_DIR/ota-img"
mkdir -p "$OTA_IMG_DIR"
cp "$BINARIES_DIR/apq8009-robot-boot.img.nonsecure" "$OTA_IMG_DIR/"
cp "$BINARIES_DIR/apq8009-robot-sysfs.ext4" "$OTA_IMG_DIR/"

# The Makefile reads the update version from a Yocto path; point it at a
# file we write in the same layout, then restore nothing (build dir only).
OS_VERSION_FILE="$BINARIES_DIR/os-version"
if [ -f "$BINARIES_DIR/../target/etc/os-version" ]; then
	cp "$BINARIES_DIR/../target/etc/os-version" "$OS_VERSION_FILE"
else
	cat "$WIREOS_SRC/ANKI_VERSION" > "$OS_VERSION_FILE"
	echo "0d" >> "$OS_VERSION_FILE"
fi
# ANKI_VERSION already ends without the dev suffix, e.g. 3.0.2 -> 3.0.2d
# (the wireos area's anki-version package writes the real file; this is
# only a fallback when it has not run yet).

mkdir -p "$BINARIES_DIR/../ota-build"
make -C "$WIREOS_SRC/ota" \
	IMG_DIR="$OTA_IMG_DIR" \
	BUILD="$BINARIES_DIR/../ota-build" \
	OS_VERSION_FILE="$OS_VERSION_FILE" \
	ANKIDEV=1 \
	devsign

make -C "$WIREOS_SRC/ota" \
	IMG_DIR="$OTA_IMG_DIR" \
	BUILD="$BINARIES_DIR/../ota-build" \
	OS_VERSION_FILE="$OS_VERSION_FILE" \
	ANKIDEV=1

cp "$BINARIES_DIR/../ota-build"/*.ota "$BINARIES_DIR/"
echo "OTA: $BINARIES_DIR/$(ls "$BINARIES_DIR" | grep '\.ota$' | head -n1)"
