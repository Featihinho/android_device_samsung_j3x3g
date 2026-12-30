#!/usr/bin/env bash
# OrangeFox Recovery 12.1 build environment for Samsung Galaxy J3 (2016) SM-J320H (j3x3g)

export LC_ALL="C"
export ALLOW_MISSING_DEPENDENCIES=true
export FOX_BUILD_DEVICE="j3x3g"
export OF_MAINTAINER="ReQo"
export FOX_BUILD_TYPE="Unofficial"
export FOX_TARGET_DEVICES="j3x3g,SM-J320H"

# Samsung device (DHTB + SEANDROIDENFORCE + 660B zero sig slot handled by bootimg.mk/dhtb_sign.py)
export FOX_SAMSUNG_DEVICE=1
export FOX_USE_SAMSUNG_SPECIAL=0

# Partition paths (verified from PIT)
export FOX_RECOVERY_INSTALL_PARTITION="/dev/block/platform/sdio_emmc/by-name/RECOVERY"
export FOX_RECOVERY_BOOT_PARTITION="/dev/block/platform/sdio_emmc/by-name/KERNEL"
export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/platform/sdio_emmc/by-name/SYSTEM"

# Display & UI (720x1280 16:9 HD Super AMOLED; OrangeFox base width=1080 -> 16:9 height=1920 => uniform 0.6667x scaling)
export OF_SCREEN_H=1920
export OF_STATUS_H=72
export OF_STATUS_INDENT_LEFT=20
export OF_STATUS_INDENT_RIGHT=20
export OF_CLOCK_POS=1
export OF_ALLOW_DISABLE_NAVBAR=1
export OF_HIDE_NOTCH=0
export OF_NO_SPLASH_CHANGE=1
export OF_USE_GREEN_LED=0
export OF_DEFAULT_TIMEZONE="TRT-3"

# SM5701 rear torch LED (/sys/class/leds/movie/brightness: 0..31; 6 = 70mA cool torch vs 31 = 320mA hot)
export OF_FLASHLIGHT_ENABLE=1
export OF_FL_PATH1="/sys/class/leds/movie"
export OF_FL_BRIGHTNESS="6"

# Legacy non-Treble / non-FBE / non-MIUI / Vanilla
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export OF_NO_RELOAD_AFTER_DECRYPTION=1
export OF_SKIP_DECRYPTED_ADOPTED_STORAGE=1
export OF_SKIP_FBE_DECRYPTION=1
export OF_DONT_PATCH_ENCRYPTED_DEVICE=1
export OF_DISABLE_MIUI_SPECIFIC_FEATURES=1
export OF_DISABLE_OTA_MENU=1
export FOX_VANILLA_BUILD=1

# Features & 16 MiB partition budget (LZMA-9 compressed)
export OF_USE_LZMA_COMPRESSION=1
export FOX_DRASTIC_SIZE_REDUCTION=0
export FOX_EXTREME_SIZE_REDUCTION=0
export FOX_COMPRESS_EXECUTABLES=0
export FOX_DELETE_MAGISK_ADDON=1
export FOX_DELETE_AROMAFM=1
export FOX_ENABLE_APP_MANAGER=1
export FOX_REMOVE_AAPT=0
export FOX_USE_NANO_EDITOR=1
export FOX_USE_UPDATED_MAGISKBOOT=1
export FOX_REMOVE_ZIP_BINARY=1
export FOX_REMOVE_BASH=1
export FOX_USE_BASH_SHELL=0
export FOX_ASH_IS_BASH=0
export FOX_USE_BUSYBOX_BINARY=0
export FOX_USE_TAR_BINARY=0
export FOX_USE_SED_BINARY=0
export FOX_USE_GREP_BINARY=0
export FOX_USE_XZ_UTILS=0
export FOX_USE_ZSTD_BINARY=0
export FOX_USE_LZ4_BINARY=0
export FOX_USE_FSCK_EROFS_BINARY=0
export FOX_USE_PATCHELF_BINARY=0

# Local ramdisk callback (fixes 32-bit LD_LIBRARY_PATH, real /cache, Linux 3.10.65 init.rc, bloat pruning)
export FOX_LOCAL_CALLBACK_SCRIPT="$PWD/device/samsung/j3x3g/fox_j3x3g_callback.sh"
