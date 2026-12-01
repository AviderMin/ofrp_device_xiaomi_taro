# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0

DEVICE_PATH := device/xiaomi/taro

$(call inherit-product, $(DEVICE_PATH)/device.mk)

# OrangeFox settings (OF_*) live in fox_taro.mk; BoardConfig.mk also includes
# it so the values are visible during board configuration.
$(call inherit-product-if-exists, $(DEVICE_PATH)/fox_taro.mk)

# One image serves the whole taro family, so the product is named after the
# platform. variant-script.sh replaces the brand and model at startup with whatever
# ro.boot.hardware.sku says the running device is.
PRODUCT_RELEASE_NAME := taro
PRODUCT_DEVICE := taro
PRODUCT_NAME := twrp_taro
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := taro
PRODUCT_MANUFACTURER := Xiaomi

# {statusicons_align} in the theme: without it the clock and battery text sit
# at the top edge of the status bar.
TW_STATUS_ICONS_ALIGN := center
