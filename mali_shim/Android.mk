LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := libshim_mali
LOCAL_SRC_FILES := libshim_mali.cpp
LOCAL_VENDOR_MODULE := true
LOCAL_MODULE_TAGS := optional
LOCAL_CFLAGS := -Wall -Wextra -Werror
# Mali r5p0 hardcodes dlopen("/system/lib/egl/libGLES_mali.so")
LOCAL_POST_INSTALL_CMD := mkdir -p $(TARGET_OUT)/lib/egl && ln -sf /vendor/lib/egl/libGLES_mali.so $(TARGET_OUT)/lib/egl/libGLES_mali.so
include $(BUILD_SHARED_LIBRARY)
