# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),taro)
include $(call all-subdir-makefiles,$(LOCAL_PATH))

# Runs after bootable/recovery/orangefox.mk (and Soong theme copy), so this
# overrides the default dhcptool -> dhcpdbg symlink, stages the maintainer
# avatar without Soong overwriting it, and prunes stale incremental artifacts.
BOARD_RECOVERY_IMAGE_PREPARE += \
    rm -f $(TARGET_RECOVERY_ROOT_OUT)/system/bin/dhcptool && \
    cp -fp $(TARGET_RECOVERY_ROOT_OUT)/system/bin/taro-wifi-dhcptool.sh $(TARGET_RECOVERY_ROOT_OUT)/system/bin/dhcptool && \
    chmod 0755 $(TARGET_RECOVERY_ROOT_OUT)/system/bin/dhcptool $(TARGET_RECOVERY_ROOT_OUT)/system/bin/taro-wifi-dhcptool.sh;
BOARD_RECOVERY_IMAGE_PREPARE += \
    mkdir -p $(TARGET_RECOVERY_ROOT_OUT)/twres/images/Default/About && \
    cp -f device/xiaomi/taro/prebuilt/maintainer.png $(TARGET_RECOVERY_ROOT_OUT)/twres/images/Default/About/maintainer.png;
BOARD_RECOVERY_IMAGE_PREPARE += \
    rm -rf \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/etc/init/twrp-device-haptics.rc \
        $(TARGET_RECOVERY_ROOT_OUT)/system/bin/cache-device-runtime.sh \
        $(TARGET_RECOVERY_ROOT_OUT)/system/bin/restore-device-runtime.sh \
        $(TARGET_RECOVERY_ROOT_OUT)/system/bin/start-device-haptics.sh \
        $(TARGET_RECOVERY_ROOT_OUT)/system/bin/taro_haptics_launcher \
        $(TARGET_RECOVERY_ROOT_OUT)/system/bin/taro-wifi-dhcp.sh \
        $(TARGET_RECOVERY_ROOT_OUT)/system/bin/debugfs_static \
        $(TARGET_RECOVERY_ROOT_OUT)/system/etc/haptics.ld.config.txt \
        $(TARGET_RECOVERY_ROOT_OUT)/system/etc/vintf/manifest/taro-vibrator.xml \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/etc/vintf/manifest/vendor.xiaomi.hw.touchfeature@1.0-service.xml \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/bin/hw/android.hardware.wifi@1.0-service \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/firmware/wlan/qca_cld/qca6490/WCNSS_qcom_cfg.ini \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/lib/modules/hos1 \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/lib/modules/miui14 \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/lib/modules/cfg80211.ko \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/lib/modules/qca_cld3_qca6490.ko \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/lib64/libops.so \
        $(TARGET_RECOVERY_ROOT_OUT)/vendor/lib64/libdisplayconfig.qti.so;
endif
