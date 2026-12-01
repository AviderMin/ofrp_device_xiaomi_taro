#!/system/bin/sh
#
# Bring up the QCA6490 WLAN stack for OrangeFox's WLAN page.
# OrangeFox sets sys.fox.wlan.up=1, init runs this one-shot service and the
# last step starts the wpa_supplicant service whose control socket the page
# uses for scan/connect.

exec >>/tmp/wifi-start.log 2>&1

echo "--- taro-wifi-prepare ---"

iface=wlan0
cnss_ready_marker=/tmp/taro-wifi-cnss-fs-ready
mounted_vendor_dlkm=0
mounted_firmware=0

log_message() {
    echo "$*"
}

is_mounted() {
    /system/bin/grep -q " $1 " /proc/mounts
}

mount_vendor_dlkm() {
    is_mounted /vendor_dlkm && return 0
    slot_suffix="$(/system/bin/getprop ro.boot.slot_suffix)"
    for device in "/dev/block/mapper/vendor_dlkm${slot_suffix}" \
                  /dev/block/mapper/vendor_dlkm; do
        [ -e "${device}" ] || continue
        /system/bin/mkdir -p /vendor_dlkm
        for fs_type in ext4 erofs; do
            if /system/bin/mount -t "${fs_type}" -o ro "${device}" /vendor_dlkm 2>/dev/null; then
                mounted_vendor_dlkm=1
                return 0
            fi
        done
    done
    return 1
}

unmount_vendor_dlkm() {
    if [ "${mounted_vendor_dlkm}" -eq 1 ] && is_mounted /vendor_dlkm; then
        if /system/bin/umount /vendor_dlkm 2>/dev/null; then
            log_message "unmounted /vendor_dlkm"
        else
            log_message "failed to unmount /vendor_dlkm"
        fi
    fi
    mounted_vendor_dlkm=0
}

unmount_firmware() {
    [ "${mounted_firmware}" -eq 1 ] || return 0
    attempt=0
    while is_mounted /firmware && [ "${attempt}" -lt 20 ]; do
        if /system/bin/umount /firmware 2>/dev/null; then
            log_message "unmounted /firmware"
            mounted_firmware=0
            return 0
        fi
        attempt=$((attempt + 1))
        /system/bin/sleep 0.1
    done
    is_mounted /firmware || mounted_firmware=0
    return 0
}

cleanup_mounts() {
    unmount_vendor_dlkm
}

trap cleanup_mounts EXIT

# insmod is the only reliable judge of whether a module fits the running
# kernel: a custom kernel may keep the stock vermagic, while uname -r reports
# its own name. Try every candidate and keep the first that loads.
insmod_first() {
    file_pattern="$1"
    mount_vendor_dlkm || true
    for directory in /lib/modules /vendor_dlkm/lib/modules /system/lib/modules \
                     /vendor/lib/modules /vendor_dlkm/lib/modules/* /vendor/lib/modules/*; do
        for candidate in "${directory}"/${file_pattern}; do
            [ -f "${candidate}" ] || continue
            if /system/bin/insmod "${candidate}"; then
                log_message "loaded ${candidate}"
                return 0
            fi
        done
    done

    log_message "no usable ${file_pattern} for kernel $(/system/bin/uname -r)"
    return 1
}

load_module() {
    module_name="$1"
    file_name="$2"
    if /system/bin/grep -q "^${module_name} " /proc/modules; then
        return 0
    fi
    insmod_first "${file_name}"
}

stage_wlan_mac() {
    target_dir=/etc/firmware/wlan/qca_cld/qca6490
    target_file="${target_dir}/wlan_mac.bin"
    /system/bin/mkdir -p "${target_dir}"

    for candidate in /persist/qca6490/wlan_mac.bin \
                     /mnt/vendor/persist/qca6490/wlan_mac.bin \
                     /persist/wlan_mac.bin \
                     /mnt/vendor/persist/wlan_mac.bin; do
        [ -s "${candidate}" ] || continue
        if /system/bin/cp -f "${candidate}" "${target_file}"; then
            /system/bin/chmod 0644 "${target_file}"
            log_message "staged factory MAC from ${candidate}"
            return 0
        fi
    done

    log_message "no factory wlan_mac.bin found in persist"
    return 0
}

signal_cnss_fs_ready() {
    if [ -w /sys/kernel/cnss/fs_ready ] && [ ! -e "${cnss_ready_marker}" ]; then
        echo 1 > /sys/kernel/cnss/fs_ready
        : > "${cnss_ready_marker}"
    fi
}

configure_ping_sockets() {
    if [ -w /proc/sys/net/ipv4/ping_group_range ]; then
        echo "0 2147483647" > /proc/sys/net/ipv4/ping_group_range
    fi
}

wait_for_iface() {
    attempt=0
    while [ ! -e "/sys/class/net/${iface}" ] && [ "${attempt}" -lt "$1" ]; do
        attempt=$((attempt + 1))
        /system/bin/sleep 0.1
    done
}

prepare_wifi() {
    slot_suffix="$(/system/bin/getprop ro.boot.slot_suffix)"
    if ! is_mounted /firmware; then
        /system/bin/mkdir -p /firmware
        if /system/bin/mount -t vfat -o ro \
            "/dev/block/bootdevice/by-name/modem${slot_suffix}" /firmware; then
            mounted_firmware=1
        fi
    fi

    if is_mounted /persist && ! is_mounted /mnt/vendor/persist; then
        /system/bin/mkdir -p /mnt/vendor/persist
        /system/bin/mount --bind /persist /mnt/vendor/persist
        /system/bin/mount -o remount,bind,ro /mnt/vendor/persist || true
    fi

    stage_wlan_mac
    signal_cnss_fs_ready

    # The driver may be built into the kernel, in which case there is nothing
    # to insmod and the interface is what matters.
    if [ ! -e "/sys/class/net/${iface}" ]; then
        load_module cfg80211 cfg80211.ko || true
        insmod_first 'qca_cld3_*.ko' || true
        unmount_vendor_dlkm
        attempt=0
        while [ ! -c /dev/wlan ] && [ "${attempt}" -lt 50 ]; do
            attempt=$((attempt + 1))
            /system/bin/sleep 0.1
        done
        if [ ! -e "/sys/class/net/${iface}" ] && [ -c /dev/wlan ]; then
            echo ON > /dev/wlan 2>/dev/null || true
        fi
        wait_for_iface 100
        [ -e "/sys/class/net/${iface}" ] || log_message "no WLAN driver produced ${iface}, trying the HAL"
    fi

    /system/bin/setprop wifi.interface "${iface}"
    if [ ! -e "/sys/class/net/${iface}" ]; then
        if [ "$(/system/bin/getprop init.svc.vendor.wifi_hal_legacy)" != "running" ]; then
            /system/bin/start vendor.wifi_hal_legacy
            attempt=0
            while [ "$(/system/bin/getprop init.svc.vendor.wifi_hal_legacy)" != "running" ]; do
                attempt=$((attempt + 1))
                if [ "${attempt}" -ge 50 ]; then
                    log_message "Wi-Fi HAL service did not start"
                    return 1
                fi
                /system/bin/sleep 0.1
            done
        fi

        if [ -x /system/bin/taro_wifi_halctl ]; then
            iface_name="$(/system/bin/taro_wifi_halctl start)" || return 1
            if [ "${iface_name}" != "${iface}" ]; then
                log_message "Wi-Fi HAL created unexpected interface: ${iface_name}"
                return 1
            fi
        fi
    fi

    [ -e "/sys/class/net/${iface}" ] || return 1
    /system/bin/ifconfig "${iface}" up
    unmount_firmware
    configure_ping_sockets

    /system/bin/mkdir -p /tmp/recovery/sockets
    /system/bin/chown wifi:wifi /tmp/recovery/sockets
    /system/bin/chmod 0770 /tmp/recovery/sockets
    # Created 0700 by recovery; the supplicant makes its socket as wifi.
    /system/bin/chmod 0711 /tmp/recovery
}

prepare_wifi || exit 1

/system/bin/rm -f "/tmp/recovery/sockets/${iface}"
/system/bin/setprop ctl.start wpa_supplicant

# The WLAN page queries the control socket immediately after the service
# reports running; give the supplicant a moment to create it.
attempt=0
while [ ! -S "/tmp/recovery/sockets/${iface}" ] && [ "${attempt}" -lt 100 ]; do
    attempt=$((attempt + 1))
    /system/bin/sleep 0.1
done
if [ ! -S "/tmp/recovery/sockets/${iface}" ]; then
    log_message "wpa_supplicant socket did not appear"
fi

log_message "WLAN runtime ready on ${iface}"
