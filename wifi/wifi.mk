# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0

# fox_16.0_wifidev's orangefox.mk requests rclone_prebuilt and fusermount3,
# while fox_16.0's external/rclone and external/libfuse3 define
# fox_cloud_mount_rclone and fox_cloud_mount_fusermount3. Package the actual
# modules here so OrangeFox NAS mounting works without modifying recovery source.
PRODUCT_PACKAGES += \
    fox_cloud_mount_fusermount3 \
    fox_cloud_mount_rclone \
    taro_wifi_halctl

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/wifi/taro-wifi-prepare.sh:recovery/root/system/bin/taro-wifi-prepare.sh \
    $(DEVICE_PATH)/wifi/taro-wifi-dhcptool.sh:recovery/root/system/bin/taro-wifi-dhcptool.sh \
    $(DEVICE_PATH)/wifi/taro-recovery-wifi.rc:recovery/root/init.recovery.wifi.rc \
    $(DEVICE_PATH)/wifi/wpa_supplicant.conf:recovery/root/system/etc/wifi/wpa_supplicant.conf \
    $(DEVICE_PATH)/wifi/wpa_supplicant.conf:recovery/root/vendor/etc/wifi/wpa_supplicant.conf \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/etc/wifi/qca6490/WCNSS_qcom_cfg.ini:recovery/root/system/etc/firmware/wlan/qca_cld/qca6490/WCNSS_qcom_cfg.ini \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/bin/hw/android.hardware.wifi@1.0-service:recovery/root/system/bin/hw/android.hardware.wifi@1.0-service \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/etc/vintf/manifest/android.hardware.wifi@1.0-service.xml:recovery/root/vendor/etc/vintf/manifest/android.hardware.wifi@1.0-service.xml \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/etc/wifi/qca6490/WCNSS_qcom_cfg.ini:recovery/root/vendor/etc/wifi/qca6490/WCNSS_qcom_cfg.ini \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/etc/wifi/vendor_cmd.xml:recovery/root/vendor/etc/wifi/vendor_cmd.xml \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib/modules/cfg80211.ko:recovery/root/system/lib/modules/cfg80211.ko \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib/modules/qca_cld3_qca6490.ko:recovery/root/system/lib/modules/qca_cld3_qca6490.ko \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/android.hardware.wifi@1.0.so:recovery/root/vendor/lib64/android.hardware.wifi@1.0.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/android.hardware.wifi@1.1.so:recovery/root/vendor/lib64/android.hardware.wifi@1.1.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/android.hardware.wifi@1.2.so:recovery/root/vendor/lib64/android.hardware.wifi@1.2.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/android.hardware.wifi@1.3.so:recovery/root/vendor/lib64/android.hardware.wifi@1.3.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/android.hardware.wifi@1.4.so:recovery/root/vendor/lib64/android.hardware.wifi@1.4.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/android.hardware.wifi@1.5.so:recovery/root/vendor/lib64/android.hardware.wifi@1.5.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/libcld80211.so:recovery/root/vendor/lib64/libcld80211.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/libwifi-hal-ctrl.so:recovery/root/vendor/lib64/libwifi-hal-ctrl.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/libwifi-hal-qcom.so:recovery/root/vendor/lib64/libwifi-hal-qcom.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/libwifi-hal.so:recovery/root/vendor/lib64/libwifi-hal.so \
    $(DEVICE_PATH)/wifi/prebuilt/vendor/lib64/libwifi-system-iface.so:recovery/root/vendor/lib64/libwifi-system-iface.so
