# TWRP for the Snapdragon Galaxy Note7 (SM-N9300)

TWRP 3.7.0 for `graceqltechn`. It opens the encrypted `/data` with the programs of the installed Android.

## Build

The base is Android 6.0.1 with TeamWin's recovery branch `android-9.0`, which the manifest already uses. Newer TWRP versions can no longer open a `/data` with full-disk encryption.

```sh
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_omni.git -b twrp-6.0
```

Add `.repo/local_manifests/graceqltechn.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="graceqlte" fetch="https://github.com/graceqlte" />
  <project path="device/samsung/graceqltechn" name="android_device_samsung_graceqltechn" remote="graceqlte" revision="android-6.0" />
  <!-- The revision our patches are made for -->
  <extend-project name="android_bootable_recovery" revision="90e5d9559065cfa8b2b9a5dbb1c5cb7a88f034fa" />
</manifest>
```

Then sync and build. This needs Java 7 or 8 and Python 2, for example in an Ubuntu 16.04 container:

```sh
repo sync -c --no-tags
. build/envsetup.sh
lunch omni_graceqltechn-eng
make recoveryimage
```

The results are `recovery.img` and, for Odin, `recovery.tar.md5` in `out/target/product/graceqltechn`.

`lunch` and `make` apply the patches in `patches/bootable_recovery` and stop if one does not fit. Each patch says what it fixes.

## Encryption

`/data` is encrypted with a key that TrustZone makes from the password. TWRP starts `vold` and `qseecomd` from the installed system for that, so no Samsung programs are needed here. Without a working `/system` and `/firmware` it cannot open `/data`.

TrustZone counts wrong passwords, and TWRP sends each one only once. After too many, `vold` asks the recovery to wipe `/data`, as in Android. TWRP does it as soon as its password page is closed, also with Cancel.

## Backups

A backup of "System Image" is one file of more than 4 GB, which does not fit on a FAT32 card. Use exFAT or the internal storage, or back up "System" instead.

## lk2nd

[lk2nd](https://github.com/msm8916-mainline/lk2nd) takes the first 512 KiB of the boot partition. When it is installed, "Boot" is only the part after it, for images, backups and zips that look for the partition by name. A zip that writes to the block device itself still overwrites lk2nd.

"Boot with lk2nd" is the whole partition, for updating lk2nd and for full backups. It is not listed without lk2nd. "Boot" is missing if lk2nd was built with another `LK2ND_PARTITION_SIZE` than 512 KiB and an image is stored behind it. After installing lk2nd for the first time, restart TWRP and then install the Android image again. TWRP looks for lk2nd only when it starts, so also restart it after removing lk2nd.

Backups of "Boot" from a TWRP without lk2nd support, or from before lk2nd was installed, hold the whole partition and are too large for "Boot". TWRP then stops with an error and skips the partitions after it, so leave out "Boot" when restoring them:

- If the backup contains lk2nd, rename its `boot.emmc.win*` files to `lk2nd.emmc.win*` and restore them as "Boot with lk2nd".
- If it does not, install the Android image with "Install Image" instead. Restoring the backup as "Boot with lk2nd" would remove lk2nd.

A backup of "Boot with lk2nd" also stops the restore on a phone without lk2nd. Leave it out there, or rename its files to `boot.emmc.win*`.

## Kernel

`prebuilt/Image.gz` is built from the branch `twrp-6.0` of [android_kernel_samsung_graceqlte](https://github.com/graceqlte/android_kernel_samsung_graceqlte/tree/twrp-6.0) with `graceqlte_twrp_defconfig`. `prebuilt/dtb.img` holds the device trees of Samsung's boot image N9300ZHU3BQB1.
