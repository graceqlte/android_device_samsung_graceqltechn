#!/sbin/sh
# lk2nd sits at the start of the boot partition and starts the image that is stored 512 KiB into it. TWRP has no setting for
# an offset and would write over lk2nd. With lk2nd installed, the name boot therefore leads to a loop device that starts
# after it, and the name lk2nd to the whole partition.

BY_NAME=/dev/block/bootdevice/by-name
LOOP=loop7
OFFSET=524288

log() {
    echo "lk2nd-boot: $1" > /dev/kmsg
}

# Better no boot partition than one that starts with lk2nd. ueventd creates a deleted link again when vold starts, but
# leaves an existing one alone, even if it leads nowhere.
hide_boot() {
    ln -sf /dev/block/none $BY_NAME/boot
    log "$1, boot is not available"
}

# The offset is set when lk2nd is built and cannot be read from it. If no image starts there but one does elsewhere, this
# lk2nd uses another offset. A file system (ext2 magic at byte 1080) is fine, and the files in it can be images.
offset_fits() {
    [ "$(dd if="$PARTITION" bs=8 skip=$((OFFSET / 8)) count=1 2>/dev/null)" = 'ANDROID!' ] && return 0
    [ "$(dd if="$PARTITION" bs=2 skip=$(((OFFSET + 1080) / 2)) count=1 2>/dev/null)" = "$(printf '\123\357')" ] && return 0
    # strings prints octal offsets, so four zeros are a multiple of 4096. lk2nd itself contains the text at other places.
    ! dd if="$PARTITION" bs=1048576 count=4 2>/dev/null | strings -o -n 8 | grep -q '0000 ANDROID!'
}

PARTITION=$(readlink -f $BY_NAME/boot)
if [ ! -b "$PARTITION" ]; then
    log "there is no boot partition yet"
    exit 0
fi

# The boot image header starts with ANDROID!, and its command line is at byte 64
MAGIC=$(dd if="$PARTITION" bs=8 count=1 2>/dev/null)
CMDLINE=$(dd if="$PARTITION" bs=64 skip=1 count=8 2>/dev/null | tr '\0' '\n' | head -n 1)
[ "$MAGIC" = 'ANDROID!' ] && [ "$CMDLINE" = lk2nd ] || exit 0

ln -s "$PARTITION" $BY_NAME/lk2nd

if ! offset_fits; then
    hide_boot "the image after lk2nd is not at $OFFSET"
    exit 0
fi

# losetup falls back to read-only without an error
if losetup -o $OFFSET /dev/block/$LOOP "$PARTITION" &&
        [ "$(cat /sys/block/$LOOP/loop/offset)" = $OFFSET ] &&
        [ "$(cat /sys/block/$LOOP/ro)" = 0 ] &&
        ln -sf /dev/block/$LOOP $BY_NAME/boot; then
    log "boot is $LOOP, $OFFSET bytes into $PARTITION"
else
    hide_boot "cannot set up $LOOP"
fi
