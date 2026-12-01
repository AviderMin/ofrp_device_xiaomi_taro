#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later

FDEVICE="taro"

fox_get_target_device() {
    local chkdev
    chkdev=$(echo "$BASH_SOURCE" | grep -w "$FDEVICE")
    if [ -n "$chkdev" ]; then
        FOX_BUILD_DEVICE="$FDEVICE"
    else
        chkdev=$(set | grep BASH_ARGV | grep -w "$FDEVICE")
        [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$1" ] && [ -z "$FOX_BUILD_DEVICE" ]; then
    fox_get_target_device
fi

if [ "$1" = "$FDEVICE" ] || [ "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
    export FOX_AB_DEVICE=1
    export FOX_VANILLA_BUILD=1
    export FOX_VIRTUAL_AB_DEVICE=1
    export FOX_SETTINGS_ROOT_DIRECTORY=/persist
    export FOX_MISCELLANEOUS_ROOT_DIRECTORY=/sdcard
    export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
    export FOX_RECOVERY_SYSTEM_PARTITION=/dev/block/mapper/system
    export FOX_RECOVERY_VENDOR_PARTITION=/dev/block/mapper/vendor
    export FOX_USE_UPDATED_MAGISKBOOT=1
    export FOX_USE_BUSYBOX_BINARY=1
    export FOX_ENABLE_APP_MANAGER=1
    export FOX_ENABLE_KERNELSU_SUPPORT=1
    export FOX_DELETE_AROMAFM=1
    export FOX_USE_BASH_SHELL=1
    export FOX_USE_TAR_BINARY=1
    export FOX_USE_XZ_UTILS=1
    export FOX_USE_LZ4_BINARY=1
    export FOX_USE_ZSTD_BINARY=1
    export FOX_USE_DATE_BINARY=1
    export FOX_TARGET_DEVICES="marble,mayfly,mondrian,diting,unicorn,thor,cupid,zeus,ingres,taro"
else
    if [ -z "$FOX_BUILD_DEVICE" ] && [ -z "$BASH_SOURCE" ]; then
        echo "I: This script requires bash. Not processing the $FDEVICE $(basename "$0")"
    fi
fi
