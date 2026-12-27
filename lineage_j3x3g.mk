# Copyright (C) 2016 The CyanogenMod Project
# Copyright (C) 2017 The LineageOS Project
# Copyright (C) 2026 ReQo (SM-J320H / j3x3g)
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Inherit from those products. Most specific first.
# J3X3G_SCRIPTLESS_HW: disable unsupported Moto Face Unlock & NFC Beam before common.mk
TARGET_DISABLE_ALTERNATIVE_FACE_UNLOCK := true
TARGET_DISABLE_NFC_BEAM := true

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit some common CM stuff.
# J3X3G_FAZ5_20_DEBLOAT: use common_mini_phone.mk (drops 45MB multi-lang LatinIME overlay; Turkish dict kept in device overlay)
$(call inherit-product, vendor/lineage/config/common_mini_phone.mk)

# Inherit device configuration
$(call inherit-product, device/samsung/j3x3g/j3x3g.mk)

## Device identifier. This must come after all inclusions
PRODUCT_DEVICE := j3x3g
PRODUCT_RELEASE_NAME := j3x3g
PRODUCT_NAME := lineage_j3x3g
PRODUCT_BRAND := samsung
PRODUCT_MODEL := Galaxy J3 (2016)
PRODUCT_MANUFACTURER := samsung

PRODUCT_GMS_CLIENTID_BASE := android-samsung

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_NAME=j3x3g \
    PRIVATE_BUILD_DESC="j3x3g-user 5.1.1 LMY47V J320HXXU0ARB1 release-keys"

BUILD_FINGERPRINT := samsung/j3x3g/j3x3g:5.1.1/LMY47V/J320HXXU0ARB1:user/release-keys
