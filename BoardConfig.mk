#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2017 The LineageOS Project
# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
#

# Inherit from common platform config
-include device/samsung/sharkls-common/BoardConfigCommon.mk

# SC8830 3G WCDMA (SM-J320H)
TARGET_BOOTLOADER_BOARD_NAME := SC8830
TARGET_OTA_ASSERT_DEVICE := j3x3g,SM-J320H

# Android 10 uses standard HIDL IRadio@1.1 RILJ

# Native SC8830 3G AT bridge via stock libsecril-client.so (@Multiclient)
BOARD_SPRD_USE_SECRIL_AT := true

# GPL source 3.10.65 kernel + separated DTB + Samsung DHTB bootimg.mk
TARGET_KERNEL_SOURCE := kernel/samsung/j3x3g
TARGET_KERNEL_CONFIG := j3x3g-dt_defconfig
BOARD_KERNEL_IMAGE_NAME := Image
# [crDroid 6 / A10] TARGET_KERNEL_MODULES removed (unsupported in lineage kernel.mk)
BOARD_KERNEL_SEPARATED_DT := true
TARGET_CUSTOM_DTBTOOL := dtbToolSprd
BOARD_CUSTOM_BOOTIMG_MK := device/samsung/j3x3g/bootimg.mk

# Init
TARGET_INIT_VENDOR_LIB := libinit_j3x3g
TARGET_RECOVERY_DEVICE_MODULES := libinit_j3x3g

# Partition & kernel configuration
BOARD_KERNEL_CMDLINE := console=ttyS1,115200n8
BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_FLASH_BLOCK_SIZE := 131072

# 720p H.264 video: 28-byte kMetadataBufferTypeCameraSource ONLY in libstagefright/omx
BOARD_USE_CAMCORDER_GRALLOC_SOURCE := true
TARGET_USES_MEDIA_EXTENSIONS := false

TARGET_SYSTEM_PROP := device/samsung/j3x3g/system.prop

# SELinux v28 enforcing rules
BOARD_SEPOLICY_DIRS += device/samsung/j3x3g/sepolicy
BOARD_PLAT_PRIVATE_SEPOLICY_DIR += device/samsung/j3x3g/sepolicy_private

# HIDL Device Manifest
DEVICE_MANIFEST_FILE += device/samsung/j3x3g/manifest.xml

# Android 10 Bionic Linker compiled-in shim table (replaces init.rc export LD_SHIM_LIBS)
TARGET_LD_SHIM_LIBS := \
    /system/bin/gpsd|libgpsshim.so \
    /system/bin/rild|librilshim.so \
    /system/lib/libril.so|librilshim.so \
    /system/lib/libreference-ril_sp.so|librilshim.so \
    /vendor/bin/hw/android.hardware.camera.provider@2.4-service|libshim_camera.so \
    /vendor/lib/hw/camera.sc8830.so|libshim_camera.so

# [A10-ota-fix]
TARGET_RECOVERY_FSTAB := device/samsung/j3x3g/rootdir/recovery.fstab

# J3X3G_GRALLOC_BITS_START
# Spreadtrum SC8830 private gralloc usage bits (0x01000000 | 0x03000000 | 0x05000000 | 0x08000000)
# J3X3G_GRALLOC_BITS_END
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x0f002400

# Double-buffered SC8830 /dev/graphics/fb0 (prevents FramebufferSurface 3rd buffer -ENOMEM)
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3
VSYNC_EVENT_PHASE_OFFSET_NS := 2000000
SF_VSYNC_EVENT_PHASE_OFFSET_NS := 6000000

# Dual-SIM HIDL RIL (slot1 + slot2)
SIM_COUNT := 2

# Faz 1: Kernel 3.10.65 (+) temizliği ve derleyici bilgisi
TARGET_KERNEL_ADDITIONAL_FLAGS := LOCALVERSION= KBUILD_BUILD_USER=reqo KBUILD_BUILD_HOST=ubuntu KBUILD_BUILD_VERSION=1
VENDOR_SECURITY_PATCH := 2022-02-05

# Scriptless mka bacon: external TWRP used, SAR mountpoints (/efs, /productinfo)
TARGET_NO_RECOVERY := true
BOARD_ROOT_EXTRA_FOLDERS := efs productinfo
