# No super partition or fastbootd on ford
TARGET_DISABLE_FASTBOOTD := true

# Inherit some common Lineage stuff (Go)
$(call inherit-product, vendor/lineage/config/common_full_go_phone.mk)
