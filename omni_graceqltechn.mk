# Inherit from the common Open Source product configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

# Inherit from the common Omni product configuration
$(call inherit-product, vendor/omni/config/common.mk)

# Device identifier. This must come after all inclusions
PRODUCT_NAME         := omni_graceqltechn
PRODUCT_DEVICE       := graceqltechn
PRODUCT_BRAND        := samsung
PRODUCT_MODEL        := SM-N9300
PRODUCT_MANUFACTURER := samsung
