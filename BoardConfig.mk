DEVICE_PATH := device/samsung/graceqltechn

# Apply our patches to bootable/recovery, and do not build without them
ifneq ($(shell sh $(DEVICE_PATH)/patches/apply.sh >/dev/null && echo ok),ok)
$(error The patches do not fit bootable/recovery)
endif

# Architecture
TARGET_ARCH         := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI      := arm64-v8a
TARGET_CPU_VARIANT  := kryo

TARGET_2ND_ARCH         := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI      := armeabi-v7a
TARGET_2ND_CPU_ABI2     := armeabi
TARGET_2ND_CPU_VARIANT  := cortex-a53

# Platform
TARGET_BOARD_PLATFORM := msm8996

# Bootloader
TARGET_NO_BOOTLOADER         := true
TARGET_BOOTLOADER_BOARD_NAME := msm8996

# Kernel
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz
TARGET_PREBUILT_DTB    := $(DEVICE_PATH)/prebuilt/dtb.img

# Boot image, the values are from Samsung's recovery.img
BOARD_KERNEL_CMDLINE := console=null androidboot.hardware=qcom user_debug=31 msm_rtb.filter=0x37 ehci-hcd.park=3 lpm_levels.sleep_disabled=1 cma=24M@0-0xffffffff rcupdate.rcu_expedited=1
# The SELinux policy denies things that TWRP has to do
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
BOARD_KERNEL_PAGESIZE    := 4096
BOARD_KERNEL_BASE        := 0x80000000
BOARD_KERNEL_OFFSET      := 0x00008000
BOARD_RAMDISK_OFFSET     := 0x02200000
BOARD_KERNEL_TAGS_OFFSET := 0x02000000
BOARD_MKBOOTIMG_ARGS := --kernel_offset  $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset    $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dt $(TARGET_PREBUILT_DTB)
# RU = recovery kernel, KU = system kernel
BOARD_MKBOOTIMG_ARGS += --board FRPPE03A002RU
BOARD_CUSTOM_BOOTIMG_MK := $(DEVICE_PATH)/bootimg.mk

# Partitions
BOARD_FLASH_BLOCK_SIZE             := 0x00040000
BOARD_BOOTIMAGE_PARTITION_SIZE     := 0x04C00000
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 0x04C00000

# File systems
TARGET_USERIMAGES_USE_EXT4 := true

# Init
#   TARGET_INCREASES_COLDBOOT_TIMEOUT - Creating the device files takes a little over the 1 second that init waits for them, and
#                                       lk2nd-boot.sh needs them. This makes it wait up to 5 seconds.
TARGET_INCREASES_COLDBOOT_TIMEOUT := true

# TWRP: user interface
#   TW_DEVICE_VERSION       - Goes up by one with every release
#   TW_BRIGHTNESS_PATH      - TWRP would find /sys/class/backlight/panel, which does not accept values
#   TW_MAX_BRIGHTNESS       - The panel accepts up to 365, but the top values are the high brightness mode for sunlight
#   TW_CUSTOM_CPU_TEMP_PATH - Zone 0 is not a CPU sensor, the kernel throttles the CPU by sensor 11
#   TW_NO_REBOOT_BOOTLOADER - Samsung has Download mode instead of fastboot
TW_DEVICE_VERSION       := 1
TW_THEME                := portrait_hdpi
TW_EXTRA_LANGUAGES      := true
TW_BRIGHTNESS_PATH      := "/sys/class/leds/lcd-backlight/brightness"
TW_MAX_BRIGHTNESS       := 255
TW_DEFAULT_BRIGHTNESS   := 128
TW_CUSTOM_CPU_TEMP_PATH := "/sys/class/thermal/thermal_zone11/temp"
TW_NO_REBOOT_BOOTLOADER := true
TW_HAS_DOWNLOAD_MODE    := true

# TWRP: storage
#   TW_NO_EXFAT_FUSE                - The kernel has its own exFAT driver
#   TARGET_USE_CUSTOM_LUN_FILE_PATH - The kernel calls the folder lun, TWRP would look for lun0 and hide the USB storage button
RECOVERY_SDCARD_ON_DATA         := true
TW_INCLUDE_NTFS_3G              := true
TW_NO_EXFAT_FUSE                := true
TARGET_USE_CUSTOM_LUN_FILE_PATH := "/sys/class/android_usb/android%d/f_mass_storage/lun/file"

# TWRP: encryption
#   TW_CRYPTO_USE_SYSTEM_VOLD   - The key comes from TrustZone, so the vold of the installed system opens /data
#   TW_CRYPTO_SYSTEM_VOLD_MOUNT - Without /firmware vold marks the footer as tampered, and Android then refuses to start.
#                                 With this TWRP does not start vold if the mount fails. It needs the /firmware line in recovery.fstab.
TW_INCLUDE_CRYPTO           := true
TW_CRYPTO_USE_SYSTEM_VOLD   := qseecomd
TW_CRYPTO_SYSTEM_VOLD_MOUNT := firmware
