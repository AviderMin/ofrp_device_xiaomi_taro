# OrangeFox WLAN Runtime

This directory contains the Wi-Fi runtime for the OrangeFox `twrp_taro`
product. OrangeFox enables its WLAN page through `OF_ENABLE_WLAN` in
`fox_taro.mk`; the device tree supplies the QCA6490 vendor stack below it.

The runtime includes the recovery service definition, vendor Wi-Fi libraries
and firmware configuration, kernel modules, the driver bring-up helper, and a
recovery-only `wpa_supplicant.conf`. OrangeFox builds and installs
`wpa_supplicant` and `wpa_cli` itself.

## Runtime Behavior

- Starts `wpa_supplicant` (and the vendor Wi-Fi HAL only when the kernel driver
  does not create `wlan0` directly) when the OrangeFox WLAN page is enabled.
  The page sets `sys.fox.wlan.up=1`; init runs `taro-wifi-prepare.sh`, which
  stages the factory `wlan_mac.bin` from `/persist`, prepares the driver,
  unmounts temporary `/vendor_dlkm` and `/firmware` mounts, and starts the
  `wpa_supplicant` service using `/system/etc/wifi/wpa_supplicant.conf`.
- Replaces `/system/bin/dhcptool` with a synchronous wrapper (`taro-wifi-dhcptool.sh`)
  over `dhcpdbg` so `net.<iface>.*` properties and `/etc/resolv.conf` are
  updated immediately on every lease acquisition or network switch.
- Uses `wlan0` and a recovery-local control socket under
  `/tmp/recovery/sockets`.
- Uses `update_config=0`, so credentials configured in recovery are held by the
  running process and are not written to the recovery image or persistent
  storage.

## Hardware Scope

The prebuilt HAL, firmware configuration and kernel modules target the
`marble` vendor Wi-Fi implementation based on Qualcomm QCA6490. They are
hardware-specific and are not a generic Wi-Fi stack for every device in the
`taro` family.

Using Wi-Fi on another device requires matching vendor libraries, firmware,
kernel modules, init definitions and VINTF declarations.

See the [parent device-tree README](../README.md) for the overall recovery
project and product layout.
