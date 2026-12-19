DEVICE_COMMON := device/amazon/mt8127-common
KERNEL_COMMON := kernel/amazon/mt8127-common
VENDOR_COMMON := vendor/amazon/mt8127-common

# Headers
TARGET_SPECIFIC_HEADER_PATH := $(DEVICE_COMMON)/include

# Inherit from the proprietary version
-include $(VENDOR_COMMON)/BoardConfigVendor.mk

# Platform
TARGET_BOARD_PLATFORM := mt8127
TARGET_BOARD_PLATFORM_GPU := mali-450mp4
BOARD_HAS_MTK_HARDWARE := true
MTK_HARDWARE := true

# Architecture
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_SMP := true
ARCH_ARM_HAVE_TLS_REGISTER := true
ARCH_ARM_HAVE_NEON := true

# Non-Treble: no vendor partition, vendor lives in /system/vendor on the
# "bigsystem" GPT (system 2304 MiB, see repartition/). A17 has no VNDK; the
# linker namespaces are disabled by the platform patches.
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# HIDL
DEVICE_MANIFEST_FILE := $(DEVICE_COMMON)/manifest.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := $(DEVICE_COMMON)/device_framework_matrix.xml
DEVICE_MATRIX_FILE := $(DEVICE_COMMON)/compatibility_matrix.xml
PRODUCT_ENFORCE_VINTF_MANIFEST_OVERRIDE := true

# Kernel Configuration
BOARD_KERNEL_IMAGE_NAME := zImage
BOARD_KERNEL_CMDLINE += androidboot.hardware=mt8127
# Q first-stage init only creates by-name links for the listed boot devices
BOARD_KERNEL_CMDLINE += androidboot.boot_devices=mtk-msdc.0
# TEMP DEBUG (17.1 bring-up): keep early init messages in dmesg
BOARD_KERNEL_CMDLINE += log_buf_len=1M
BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
TARGET_KERNEL_SOURCE := $(KERNEL_COMMON)
TARGET_KERNEL_CLANG_COMPILE := false
TARGET_KERNEL_ADDITIONAL_FLAGS := HOSTCFLAGS="-fuse-ld=lld -Wno-unused-command-line-argument"
BOARD_MKBOOTIMG_ARGS := --cmdline "$(BOARD_KERNEL_CMDLINE)" --base 0x80000000 --pagesize 2048 --kernel_offset 0x00008000 --ramdisk_offset 0x04000000 --second_offset 0x00f00000 --tags_offset 0x00000100

# Kernel Toolchain (must stay on GCC 4.8: GCC 4.9 kernels reset before ram console init)
TARGET_KERNEL_CROSS_COMPILE_PREFIX := arm-eabi-
KERNEL_TOOLCHAIN := $(shell pwd)/prebuilts/gcc/linux-x86/arm/$(TARGET_KERNEL_CROSS_COMPILE_PREFIX)4.8/bin

# Wi-Fi
BOARD_WLAN_DEVICE := MediaTek
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_mt66xx
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_mt66xx
WIFI_DRIVER_FW_PATH_PARAM := "/dev/wmtWifi"
WIFI_DRIVER_FW_PATH_AP := "AP"
WIFI_DRIVER_FW_PATH_STA := "STA"
WIFI_DRIVER_FW_PATH_P2P := "P2P"
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wmtWifi"
WIFI_DRIVER_STATE_ON := "1"
WIFI_DRIVER_STATE_OFF := "0"

# Bluetooth
BOARD_HAVE_BLUETOOTH := true
BOARD_HAVE_BLUETOOTH_MTK := true
BOARD_BLUETOOTH_DOES_NOT_USE_RFKILL := true
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(DEVICE_COMMON)/bluetooth

# Graphics & SurfaceFlinger
BOARD_EGL_CFG := $(DEVICE_COMMON)/configs/egl.cfg
BOARD_EGL_NEEDS_HANDLE_VALUE := true
USE_OPENGL_RENDERER := true
TARGET_USES_OVERLAY := true
TARGET_USES_ION := true
TARGET_USES_HWC2 := false
TARGET_USES_VULKAN := false
$(call soong_config_set_bool,libui,legacy_gralloc,true)
# A17 libion is a stub unless legacy_impl is set (MTK blobs use the legacy ION ioctls)
$(call soong_config_set_bool,libion,legacy_impl,true)
BOARD_USES_LEGACY_MMAP := true
MAX_EGL_CACHE_KEY_SIZE := 12*1024
MAX_EGL_CACHE_SIZE := 1024*1024

TARGET_HAS_LEGACY_CAMERA_HAL1 := true

# Memory (1 GiB RAM, kernel 3.10 has the memfd backport)
MALLOC_SVELTE := true
$(call soong_config_set,art,has_memfd_backport,true)
TARGET_USES_MEDIA_EXTENSIONS := true

TARGET_FORCE_HWC_FOR_VIRTUAL_DISPLAYS := true
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3

# Partitions & Filesystem
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
# The A17 recovery ramdisk is about 24 MB raw: gzip leaves it at 99% of the
# 16 MiB partition, which the OTA size check rejects. xz needs CONFIG_RD_XZ.
BOARD_RAMDISK_USE_XZ := true
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2415919104
BOARD_USERDATAIMAGE_PARTITION_SIZE := 5197381120
# Q's OTA generator sizes its stash from the cache partition (mmcblk0p12, 128 MiB)
BOARD_CACHEIMAGE_PARTITION_SIZE := 134217728
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_FLASH_BLOCK_SIZE := 131072
TARGET_USERIMAGES_USE_EXT4 := true
BLOCK_BASED_OTA := true
AB_OTA_UPDATER := false
BOARD_AVB_ENABLE := false
BOARD_NO_RECOVERY_PATCH := true
# /metadata is a tmpfs (aconfigd needs it); tombstones go to /data
BOARD_ROOT_EXTRA_FOLDERS := metadata
BOARD_ROOT_EXTRA_SYMLINKS := /data/tombstones:/tombstones

# Vold
TARGET_USE_CUSTOM_LUN_FILE_PATH := /sys/devices/platform/mt_usb/musb-hdrc.0.auto/gadget/lun%d/file

# Shims: added to the blobs' DT_NEEDED by vendor/amazon/mt8127-common/patch-shims.sh

# TWRP Recovery
ifneq (,$(strip $(wildcard bootable/recovery-twrp/twrp.cpp)))
RECOVERY_VARIANT := twrp
endif
DEVICE_RESOLUTION := 600x1024
TW_EXCLUDE_MTP := false
RECOVERY_SDCARD_ON_DATA := true
TW_BRIGHTNESS_PATH := /sys/devices/platform/leds-mt65xx/leds/lcd-backlight/brightness
TARGET_RECOVERY_LCD_BACKLIGHT_PATH := /sys/devices/platform/leds-mt65xx/leds/lcd-backlight/brightness
RECOVERY_GRAPHICS_USE_LINELENGTH := true
RECOVERY_FSTAB_VERSION := 2
TW_THEME := landscape_mdpi
RECOVERY_TOUCHSCREEN_SWAP_XY := true
RECOVERY_TOUCHSCREEN_FLIP_X := true
BOARD_HAS_FLIPPED_SCREEN := true

# SELinux / Seccomp
BOARD_SECCOMP_POLICY += $(DEVICE_COMMON)/seccomp
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_COMMON)/sepolicy

# Build guards
WITHOUT_CHECK_API := true

# Legacy MTK daemons violate many neverallows (userdebug only)
SELINUX_IGNORE_NEVERALLOWS := true

# Nougat blobs list DT_NEEDED libs the prebuilt modules do not declare
BUILD_BROKEN_PREBUILT_ELF_FILES := true
