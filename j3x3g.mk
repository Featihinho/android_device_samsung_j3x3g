#
# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2018 The LineageOS Project
# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
#

# Device overlays (PRODUCT_PACKAGE_OVERLAYS takes priority over vendor/lineage DEVICE_PACKAGE_OVERLAYS and sharkls-common)
PRODUCT_PACKAGE_OVERLAYS += device/samsung/j3x3g/overlay

# Clean j3x3g hardware permissions (no magnetometer/compass)
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/configs/permissions/handheld_core_hardware.xml:system/etc/permissions/handheld_core_hardware.xml \
    device/samsung/j3x3g/configs/permissions/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml

# Stock 3G WCDMA audio configs (system + vendor)
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/configs/audio/audio_hw.xml:system/etc/audio_hw.xml \
    device/samsung/j3x3g/configs/audio/audio_para:system/etc/audio_para \
    device/samsung/j3x3g/configs/audio/audio_policy.conf:system/etc/audio_policy.conf \
    device/samsung/j3x3g/configs/audio/codec_pga.xml:system/etc/codec_pga.xml \
    device/samsung/j3x3g/configs/audio/tiny_hw.xml:system/etc/tiny_hw.xml \
    device/samsung/j3x3g/configs/audio/audio_hw.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_hw.xml \
    device/samsung/j3x3g/configs/audio/audio_para:$(TARGET_COPY_OUT_VENDOR)/etc/audio_para \
    device/samsung/j3x3g/configs/audio/codec_pga.xml:$(TARGET_COPY_OUT_VENDOR)/etc/codec_pga.xml \
    device/samsung/j3x3g/configs/audio/tiny_hw.xml:$(TARGET_COPY_OUT_VENDOR)/etc/tiny_hw.xml

# Vendor Wi-Fi supplicant overlays (wpa_supplicant.conf built via wpa_supplicant_conf.mk)
PRODUCT_COPY_FILES += \
    device/samsung/sharkls-common/configs/wpa_supplicant/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf \
    device/samsung/sharkls-common/configs/wpa_supplicant/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf

# Stock Broadcom BCM47520 GPS configs
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/configs/gps/gps.conf:system/etc/gps.conf \
    device/samsung/j3x3g/configs/gps/gps.xml:system/etc/gps.xml

# Proprietary vendor blobs (first-wins)
$(call inherit-product-if-exists, vendor/samsung/j3x3g/j3x3g-vendor.mk)

# Clean j3x3g 3G ramdisk .rc / fstab / ueventd files
$(call inherit-product, device/samsung/j3x3g/rootdir/rootdir.mk)

# Common SC8830 platform packages & configs
$(call inherit-product, device/samsung/sharkls-common/sharkls.mk)

# j3x3g compiled shims & RIL/GPS support
PRODUCT_PACKAGES += \
    librilshim \
    libgpsshim \
    libsecnativefeature

# Maintainer & RIL default properties

PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.adb.secure=0 \
    ro.adb.nonblocking_ffs=0 \
    ro.secure=1 \
    sys.usb.configfs=0 \
    sys.usb.ffs.aio_compat=1 \
    persist.sys.usb.config=adb \
    rild.libpath=/vendor/lib/libreference-ril_sp.so \
    rild.libpath2=/vendor/lib/libreference-ril_sp.so

PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=mali

# Android 10 HIDL Camera Provider (HAL1 legacy/0) & Shims
PRODUCT_PACKAGES += \
    android.hardware.camera.provider@2.4-impl \
    android.hardware.camera.provider@2.4-service \
    libshim_camera \
    libcamera_client_vendor

# J3X3G_HIDL_HAL_START
# Android 10 Graphics & Audio HIDL HALs (legacy sc8830 passthrough/adapter)
PRODUCT_PACKAGES += \
    android.hardware.graphics.allocator@2.0-impl \
    android.hardware.graphics.allocator@2.0-service \
    android.hardware.graphics.mapper@2.0-impl \
    android.hardware.graphics.composer@2.1-impl \
    android.hardware.graphics.composer@2.1-service \
    android.hardware.audio@2.0-service \
    android.hardware.audio@2.0-impl \
    android.hardware.audio.effect@2.0-impl
# J3X3G_HIDL_HAL_END

# J3X3G_AUDIO_XML_START
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/configs/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/a2dp_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml
# J3X3G_AUDIO_XML_END

# J3X3G_CORE_HIDL_HAL_START
# Android 10 Core Security & Hardware HIDL HALs
PRODUCT_PACKAGES += \
    android.hardware.keymaster@3.0-impl \
    android.hardware.keymaster@3.0-service \
    android.hardware.configstore@1.1-service \
    android.hardware.light@2.0-impl \
    android.hardware.light@2.0-service \
    android.hardware.power@1.0-impl \
    android.hardware.power@1.0-service
# J3X3G_CORE_HIDL_HAL_END

# Wi-Fi HIDL 1.3, Bluetooth 1.0, Sensors 1.0, Shims & Vendor Deps
PRODUCT_PACKAGES += \
    android.hardware.wifi@1.0-service \
    wificond \
    wpa_supplicant.conf \
    android.hardware.bluetooth@1.0-service \
    android.hardware.bluetooth@1.0-impl \
    android.hardware.sensors@1.0-service \
    android.hardware.sensors@1.0-impl \
    android.hardware.sensors@1.0 \
    android.hardware.radio@1.0 \
    android.hardware.radio@1.1 \
    android.hardware.radio.deprecated@1.0 \
    libshim_mali \
    libengbt \
    libiwnpi \
    libstlport_j3x3g \
    libstlport_j3x3g_vendor \
    libmemoryheapion \
    libsqlite \
    ViaBrowser

# J3X3G_FAZ5_21_SPEED_APPS: AOT speed-compile compact core UI & first-boot setup apps
# (SystemUI & Launcher3QuickStep are in vendor/lineage/config/common.mk;
# PrebuiltGmsCore uses compact 2.3MB speed-profile; PermissionController + SetupWizardPrebuilt
# eliminate the 4x 15s GrantDefaultRolesRequest timeouts during SetupWizard)
PRODUCT_DEXPREOPT_SPEED_APPS += \
    Settings \
    LatinIME \
    GoogleServicesFramework \
    PermissionController \
    SetupWizardPrebuilt

# Embedded MindTheGapps 10.0 (ARM)
$(call inherit-product-if-exists, vendor/mindthegapps/mindthegapps.mk)
