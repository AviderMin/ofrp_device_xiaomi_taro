#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tree_root="$(cd "${script_dir}/.." && pwd)"
fox_source="${FOX_SOURCE:-$(pwd)}"
fox_product="${FOX_PRODUCT:-twrp_taro}"

case "${fox_product}" in
    twrp_taro)
        ;;
    *)
        echo "Unsupported OrangeFox product: ${fox_product}" >&2
        exit 1
        ;;
esac

if [[ ! -f "${fox_source}/build/envsetup.sh" ]]; then
    echo "OrangeFox source not found at: ${fox_source}" >&2
    echo "Run from the OrangeFox source root or set FOX_SOURCE." >&2
    exit 1
fi

fox_source="$(cd "${fox_source}" && pwd)"
target_tree="${fox_source}/device/xiaomi/taro"

if [[ "${tree_root}" != "${target_tree}" ]]; then
    command -v rsync >/dev/null || {
        echo "rsync is required to copy the device tree." >&2
        exit 1
    }
    mkdir -p "${target_tree}"
    rsync -a --delete \
        --exclude=.git \
        --exclude=.github \
        --exclude=.codex-cache \
        --exclude=.codex-context \
        "${tree_root}/" "${target_tree}/"
fi

cd "${fox_source}"

export FOX_BUILD_DEVICE=taro
export ALLOW_MISSING_DEPENDENCIES=true

if [[ -z "${SOONG_GOMEMLIMIT:-}" ]] && [[ -r /proc/meminfo ]]; then
    mem_kib="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
    if [[ -n "${mem_kib}" ]] && [[ "${mem_kib}" -gt 0 ]]; then
        export SOONG_GOMEMLIMIT="$((mem_kib * 70 / 100 / 1024))MiB"
        echo "Soong memory ceiling: SOONG_GOMEMLIMIT=${SOONG_GOMEMLIMIT} (70% of MemTotal)"
    fi
fi

set +u
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "${fox_product}-bp2a-eng"
product_out="$(get_build_var PRODUCT_OUT)"
m "${BUILD_JOBS:--j$(nproc)}" recoveryimage
set -u

image="${product_out}/OrangeFox-R12.0-Unofficial-taro.img"
zip="${product_out}/OrangeFox-R12.0-Unofficial-taro.zip"
[[ -s "${image}" ]] || {
    echo "Build completed without an OrangeFox image: ${image}" >&2
    exit 1
}
[[ -s "${zip}" ]] || {
    echo "Build completed without an OrangeFox zip: ${zip}" >&2
    exit 1
}

echo "Built: ${image}"
echo "Built: ${zip}"
sha256sum "${image}" "${zip}"
