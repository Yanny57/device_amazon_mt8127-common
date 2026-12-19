#!/bin/bash
# Apply the platform patches for LineageOS 24.0 on ford.
# Run from the top of the source tree after `repo sync`. It first applies the
# Galaxy S2 LOS 24.0 set and the shared klte set (patches/klte-patches, pinned in
# local_manifests/ford.xml, which also runs galaxys2-patches), then the mt8127
# patches below. Pass --mt8127-only if the S2/klte sets are already applied.
ROOT="${PWD}"
DEVICE_DIR="device/amazon/mt8127-common"

if [ "$1" != "--mt8127-only" ]; then
    KLTE="${ROOT}/patches/klte-patches/LOS-24.0/apply.sh"
    [ -f "${KLTE}" ] || { echo "${KLTE} not found (repo sync with ford.xml first)" >&2; exit 1; }
    # The klte set also patches repos only klte uses (dt.img, qcom power/wlan, RIL);
    # those patches are inert on ford.
    bash "${KLTE}" "${ROOT}" || { echo "S2/klte platform patches failed" >&2; exit 1; }
fi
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
