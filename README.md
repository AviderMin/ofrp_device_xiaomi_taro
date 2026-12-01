# OrangeFox Device Tree for Xiaomi Taro

An unofficial OrangeFox R12.0 (fox_16.0) device tree for Xiaomi devices in the
`taro` platform family. It builds a shared arm64, A/B recovery image with a
dedicated recovery partition and selects the running device's identity and
hardware-specific modules at startup.

This branch (`fox_16.0_wifi`) targets the OrangeFox `fox_16.0` manifest and
uses the upstream `fox_16.0_wifidev` recovery branch through
[`manifests/fox_16.0_wifi.xml`](manifests/fox_16.0_wifi.xml). The WLAN page and
its QCA6490 runtime are part of the product.

## Target Devices

| Codename   | Device                           | SoC    |
| ---------- | -------------------------------- | ------ |
| `marble`   | Redmi Note 12 Turbo / POCO F5    | SM7475 |
| `mayfly`   | Xiaomi 12S                       | SM8475 |
| `mondrian` | Redmi K60 / POCO F5 Pro          | SM8475 |
| `diting`   | Redmi K50 Ultra / Xiaomi 12T Pro | SM8475 |
| `unicorn`  | Xiaomi 12S Pro                   | SM8475 |
| `thor`     | Xiaomi 12S Ultra                 | SM8475 |
| `cupid`    | Xiaomi 12                        | SM8450 |
| `zeus`     | Xiaomi 12 Pro                    | SM8450 |
| `ingres`   | Redmi K50 Gaming / POCO F4 GT    | SM8450 |

One recovery image serves the whole family. The bootloader-reported
`ro.boot.hardware.sku` and `ro.boot.hwc` choose the runtime brand, model and
OrangeFox device name.

## Build

Use an OrangeFox `fox_16.0` source tree on a Linux x86_64 host:

```bash
repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0
git clone -b fox_16.0_wifi <this-device-tree> device/xiaomi/taro
mkdir -p .repo/local_manifests
cp device/xiaomi/taro/manifests/fox_16.0_wifi.xml .repo/local_manifests/
repo sync -c -j4 --no-clone-bundle --no-tags

export FOX_BUILD_DEVICE=taro
source build/envsetup.sh
lunch twrp_taro-bp2a-eng
mka recoveryimage
```

Or run the device-tree build helper from the source root:

```bash
FOX_SOURCE=$(pwd) bash device/xiaomi/taro/scripts/build.sh
```

The OrangeFox packaging step produces:

- `out/target/product/taro/OrangeFox-R12.0-Unofficial-taro.img`
- `out/target/product/taro/OrangeFox-R12.0-Unofficial-taro.zip`

## Configuration Layout

- `fox_taro.mk` holds all OrangeFox `OF_*` settings and is included by
  `BoardConfig.mk`.
- `vendorsetup.sh` exports the `FOX_*` build variables, gated on
  `FOX_BUILD_DEVICE=taro`.
- `wifi/` contains the QCA6490 vendor stack and the on-demand WLAN bring-up
  used by OrangeFox's WLAN page. OrangeFox itself builds `wpa_supplicant` and
  `wpa_cli` when `OF_ENABLE_WLAN` is set.

## Features

- OrangeFox R12.0 recovery userspace based on Android 16/API 36 sources
- arm64 A/B recovery with dynamic partitions and fastbootd
- File-based encryption and metadata encryption using fscrypt policy v2
- QTI Keymaster, KeyMint, Gatekeeper and boot-control services, plus an AOSP
  AIDL health service
- ADB, MTP, sideload, USB OTG and recovery partition tools
- EROFS logical partitions and Android Verified Boot support
- Runtime device identification for regional Xiaomi, Redmi and POCO models
- Touch-module selection for different vendor kernel configurations
- OrangeFox WLAN page backed by the QCA6490 vendor stack

This is an unofficial community project and is not affiliated with Xiaomi,
Team Win Recovery Project or the OrangeFox Recovery Project.
