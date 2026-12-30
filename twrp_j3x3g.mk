# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
# OrangeFox Recovery 12.1 product configuration

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := j3x3g
PRODUCT_NAME := twrp_j3x3g
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-J320H
PRODUCT_MANUFACTURER := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung

# Copy device-specific recovery init & ueventd scripts
PRODUCT_COPY_FILES += \
    device/samsung/j3x3g/recovery/root/init.recovery.sc8830.rc:root/init.recovery.sc8830.rc \
    device/samsung/j3x3g/recovery/root/ueventd.sc8830.rc:$(TARGET_COPY_OUT_RECOVERY)/root/ueventd.sc8830.rc

# Recovery properties for legacy Linux 3.10.65 / SC8830 non-ConfigFS USB Gadget
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hardware=sc8830 \
    ro.board.platform=sc8830 \
    ro.product.board=SC8830 \
    ro.orangefox.device_model=SM-J320H \
    sys.usb.configfs=0 \
    sys.usb.ffs.aio_compat=1 \
    ro.adb.nonblocking_ffs=0 \
    ro.adb.secure=0 \
    ro.secure=0 \
    ro.debuggable=1 \
    persist.sys.usb.config=mtp,adb
