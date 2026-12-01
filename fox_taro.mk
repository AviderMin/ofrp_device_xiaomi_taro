# SPDX-License-Identifier: GPL-3.0-or-later
#
# OrangeFox settings for the shared taro recovery image.
# BoardConfig.mk includes this file; all OF_* variables belong here.

OF_MAINTAINER := AviderMin
OF_FORCE_PREBUILT_KERNEL := 1

# A/B device with a dedicated recovery partition.
OF_AB_DEVICE_WITH_RECOVERY_PARTITION := 1
# The recovery image is ramdisk-only; a full ramdisk reflash is required.
OF_RECOVERY_AB_FULL_REFLASH_RAMDISK := 1

# The WLAN page and its runtime are part of this product.
OF_ENABLE_WLAN := 1
OF_WLAN_AP := 1
FOX_REMOTE_DASHBOARD := 1

OF_DEFAULT_KEYMASTER_VERSION := 4.1
OF_NO_REFLASH_CURRENT_ORANGEFOX := 0
OF_SETTINGS_ROOT_DIRECTORY := /persist
OF_MISCELLANEOUS_ROOT_DIRECTORY := /sdcard
OF_ALLOW_EARLY_SETTINGS_LOAD := 1

# UI geometry shared by the taro family (2400px-tall panels).
OF_SCREEN_H := 2400
OF_STATUS_H := 100
OF_STATUS_INDENT_LEFT := 48
OF_STATUS_INDENT_RIGHT := 48
OF_HIDE_NOTCH := 1
OF_CLOCK_POS := 1

OF_FLASHLIGHT_ENABLE := 1
OF_ALLOW_DISABLE_NAVBAR := 0
OF_USE_GREEN_LED := 0
OF_QUICK_BACKUP_LIST := /boot;/data;
OF_SKIP_MULTIUSER_FOLDERS_BACKUP := 1
OF_ENABLE_ALL_PARTITION_TOOLS := 1
OF_ENABLE_USB_STORAGE := 0
OF_OPTIONS_LIST_NUM := 9
OF_DISABLE_OTA_MENU := 1
OF_USE_DMCTL := 1
