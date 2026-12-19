#!/bin/bash
# Apply the mt8127 platform patches for LineageOS 24.0.
# Run from the top of the source tree after `repo sync`, after the Galaxy S2
# LOS 24.0 platform patches (galaxys2-patches) are applied.
ROOT="${PWD}"
DEVICE_DIR="device/amazon/mt8127-common"
REPOSITORIES=(
    'frameworks/av'
    'frameworks/base'
    'frameworks/native'
    'hardware/interfaces'
    'device/lineage/sepolicy'
    'packages/apps/AudioFX'
    'packages/modules/Bluetooth'
    'system/vold'
)

for repository in "${REPOSITORIES[@]}"; do
    cd "${ROOT}/${repository}" || exit 1

    git am --whitespace=nowarn --keep-cr "${ROOT}/${DEVICE_DIR}/patches/${repository}"/*.patch || {
        echo "Failed to apply patches to ${repository}" >&2
        exit 1
    }

    cd "${ROOT}"
done
