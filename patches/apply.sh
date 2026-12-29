#!/bin/sh
# Apply our patches to bootable/recovery. Running it again is fine, it stops if a patch does not fit.
set -eu
patches=$(cd "$(dirname "$0")" && pwd)/bootable_recovery
cd "$patches/../../../../../bootable/recovery"

for patch in "$patches"/*.patch; do
    name=$(basename "$patch")
    if git apply --check --reverse "$patch" 2>/dev/null; then
        echo "already applied: $name"
    elif git apply --check "$patch"; then
        git apply "$patch"
        echo "applied: $name"
    else
        echo "does not fit: $name, it needs TeamWin's commit 90e5d9559065 without other changes in bootable/recovery" >&2
        exit 1
    fi
done
