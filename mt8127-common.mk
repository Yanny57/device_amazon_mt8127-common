DEVICE_COMMON := device/amazon/mt8127-common
VENDOR_COMMON := vendor/amazon/mt8127-common

# Device overlay
DEVICE_PACKAGE_OVERLAYS += $(DEVICE_COMMON)/overlay

# Install init.d scripts
PRODUCT_COPY_FILES += \
    $(DEVICE_COMMON)/configs/99exfat-support:system/etc/init.d/99exfat-support


$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)

# Device uses high-density artwork where available
PRODUCT_AAPT_CONFIG := normal mdpi
PRODUCT_AAPT_PREF_CONFIG := mdpi

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.barometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.barometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.sensor.stepcounter.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.stepcounter.xml \
    frameworks/native/data/etc/android.hardware.sensor.stepdetector.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.stepdetector.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.software.sip.voip.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.sip.voip.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml

# Init scripts, ueventd rules and fstab (vendor is a directory on /system)
PRODUCT_COPY_FILES += \
    $(DEVICE_COMMON)/rootdir/init.mt8127.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.mt8127.rc \
    $(DEVICE_COMMON)/rootdir/init.mt8127.usb.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.mt8127.usb.rc \
    $(DEVICE_COMMON)/rootdir/ueventd.mt8127.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc \
    $(DEVICE_COMMON)/rootdir/fstab.mt8127:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.mt8127

# Config files
PRODUCT_COPY_FILES += \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_audio.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_telephony.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_telephony.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video_le.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video.xml \
    $(DEVICE_COMMON)/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    $(DEVICE_COMMON)/media/media_codecs_mediatek_video.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_mediatek_video.xml \
    $(DEVICE_COMMON)/media/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
    $(DEVICE_COMMON)/media/media_profiles.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    $(DEVICE_COMMON)/media/mtk_omx_core.cfg:$(TARGET_COPY_OUT_VENDOR)/etc/mtk_omx_core.cfg \
    $(DEVICE_COMMON)/seccomp/mediacodec-seccomp.policy:$(TARGET_COPY_OUT_VENDOR)/etc/seccomp_policy/mediacodec.policy

# WiFi nvram
PRODUCT_COPY_FILES += \
    $(DEVICE_COMMON)/nvram/WIFI:$(TARGET_COPY_OUT_VENDOR)/etc/nvram/WIFI \
    $(DEVICE_COMMON)/nvram/WIFI_CUSTOM:$(TARGET_COPY_OUT_VENDOR)/etc/nvram/WIFI_CUSTOM

# Audio: 7.1 HIDL wrapper around the Nougat MTK HAL. The service runs on
# /dev/binder because the blob talks to NvRAMAgent (see audio/service.cpp).
PRODUCT_PACKAGES += \
    android.hardware.audio.service.mt8127 \
    android.hardware.audio@7.1-impl \
    android.hardware.audio.effect@7.0-impl \
    audio.primary.mt8127 \
    audio.r_submix.default \
    audio.usb.default \
    libalsautils \
    libnvramagentclient \
    libtinyalsa \
    libtinycompress \
    libtinyxml

PRODUCT_COPY_FILES += \
    $(DEVICE_COMMON)/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/a2dp_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml

# Bluetooth
PRODUCT_PACKAGES += \
    android.hardware.bluetooth@1.0-impl \
    android.hardware.bluetooth@1.0-service

# Camera: MTK HAL1 through the legacy provider (patches/frameworks_av, hardware_interfaces)
PRODUCT_PACKAGES += \
    android.hardware.camera.provider@2.4-impl \
    android.hardware.camera.provider@2.4-service \
    camera.device@1.0-impl

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm@1.0-impl \
    android.hardware.drm@1.0-service \
    android.hardware.drm-service.clearkey

# Gatekeeper: the blobs have none, use AOSP's software one
PRODUCT_PACKAGES += \
    android.hardware.gatekeeper@1.0-service.software

# Graphics: the allocator and mapper stay passthrough (legacy Mali FB buffers
# only work in the allocating process); the composer wraps HWC1 through
# hwc2on1adapter and imports FB handles as unregistered clones.
PRODUCT_PACKAGES += \
    android.hardware.graphics.allocator@2.0-impl \
    android.hardware.graphics.composer@2.1-service \
    android.hardware.graphics.mapper@2.0-impl \
    libEGL_mali \
    libion

# Health
PRODUCT_PACKAGES += \
    android.hardware.health@2.1-impl \
    android.hardware.health@2.1-service

# HIDL
PRODUCT_ENFORCE_VINTF_MANIFEST_OVERRIDE := true

# Keymaster (software)
PRODUCT_PACKAGES += \
    android.hardware.keymaster@4.1-service

# Lights (/sys/class/leds/lcd-backlight)
PRODUCT_PACKAGES += \
    android.hardware.light-service.lineage

# Sensors
PRODUCT_PACKAGES += \
    android.hardware.sensors@1.0-impl \
    android.hardware.sensors@1.0-service

# The sensors HAL reads /dev/input and the camera HAL keeps its calibration in
# /data/nvram, which the stock service rcs don't grant
PRODUCT_COPY_FILES += \
    $(DEVICE_COMMON)/rootdir/sensors-override.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/sensors-override.rc \
    $(DEVICE_COMMON)/rootdir/camera-provider-override.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/camera-provider-override.rc

# Shims: ABI fixes for the Nougat blobs
PRODUCT_PACKAGES += \
    libshim_libbinder \
    libshim_liblog \
    libshim_libwvm \
    libshim_libcamera \
    libshim_gui \
    libshim_audio \
    libshim_sensor

# USB
PRODUCT_PACKAGES += \
    android.hardware.usb@1.3-service.basic

# Vendor binder context manager (camera provider, composer)
PRODUCT_PACKAGES += \
    vndservicemanager

# Wifi
PRODUCT_PACKAGES += \
    android.hardware.wifi@1.0-service.legacy \
    hostapd \
    lib_driver_cmd_mt66xx \
    libwpa_client \
    wificond \
    wpa_supplicant

# Kernel 3.10: Pie cgroup and task profiles
PRODUCT_COPY_FILES += \
    system/core/libprocessgroup/profiles/cgroups_28.json:$(TARGET_COPY_OUT_VENDOR)/etc/cgroups.json \
    system/core/libprocessgroup/profiles/task_profiles_28.json:$(TARGET_COPY_OUT_VENDOR)/etc/task_profiles.json

# Two-stage init: first-stage init mounts /system from the ramdisk fstab
PRODUCT_COPY_FILES += \
    $(DEVICE_COMMON)/rootdir/fstab.mt8127:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt8127

$(call inherit-product, $(SRC_TARGET_DIR)/product/non_ab_device.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_l_mr1.mk)

WITH_EXFAT := true

# Android Go (low-RAM) profile for the 1 GB ford
$(call inherit-product, build/make/target/product/go_defaults.mk)

# go_defaults only sets the heap limits; without these ART starts every heap at
# 2m with 2m max free and 0.5 target utilization, so apps GC several times a
# second (YouTube ANRs, browser jank). Values from phone-xhdpi-1024-dalvik-heap.mk.
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.heapstartsize=8m \
    dalvik.vm.heaptargetutilization=0.75 \
    dalvik.vm.heapminfree=512k \
    dalvik.vm.heapmaxfree=8m

$(call inherit-product-if-exists, frameworks/native/build/phone-xxhdpi-2048-hwui-memory.mk)

# Kernel 3.10 has no userfaultfd: ART uses the CC collector
PRODUCT_ENABLE_UFFD_GC := false

# No dm-verity: decompressed capexes on /data would be dropped by apexd
PRODUCT_COMPRESSED_APEX := false
OVERRIDE_PRODUCT_COMPRESSED_APEX := false

# Get non-open-source specific aspects
$(call inherit-product-if-exists, $(VENDOR_COMMON)/mt8127-common-vendor.mk)
