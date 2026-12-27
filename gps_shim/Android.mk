LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_SRC_FILES := libgpsshim.cpp
LOCAL_SHARED_LIBRARIES := libgui libutils libcutils liblog libdl libssl libcrypto
LOCAL_CFLAGS := -Wno-unused-parameter -DNEED_CRYPTO_MALLOC_SHIM -DNEED_SSL_CTX_CTRL_SHIM
LOCAL_MODULE := libgpsshim
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_CLASS := SHARED_LIBRARIES

# [A10-fix-gpsshim]
LOCAL_C_INCLUDES += frameworks/native/libs/sensor/include
LOCAL_SHARED_LIBRARIES += libsensor liblog
include $(BUILD_SHARED_LIBRARY)
