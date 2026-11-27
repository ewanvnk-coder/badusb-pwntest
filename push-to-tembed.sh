#!/bin/bash
# Copy the BadUSB payloads onto the T-Embed SD card's /badusb/ folder.
# The T-Embed must be in USB mass-storage mode first (pick USB in its launcher).
# Needs root to mount: run as  sudo ./push-to-tembed.sh
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "run with sudo: sudo $0"
    exit 1
fi

SRC="$(cd "$(dirname "$0")" && pwd)/payloads"
MNT=/mnt/tembed-sd

DEV=""
for d in /sys/block/sd*; do
    if grep -q "T-Embed SD" "$d/device/model" 2>/dev/null; then
        DEV=/dev/$(basename "$d")
    fi
done
if [ -z "$DEV" ]; then
    echo "T-Embed SD not found. Pick USB in the T-Embed launcher first."
    exit 1
fi
PART=${DEV}1
[ -b "$PART" ] || PART=$DEV
echo "device: $PART"

mkdir -p "$MNT"
if ! mountpoint -q "$MNT"; then
    mount -t vfat -o uid=1000,gid=1000,umask=022 "$PART" "$MNT"
fi
trap 'sync; umount "$MNT" 2>/dev/null && echo "unmounted, safe to unplug" || true' EXIT

mkdir -p "$MNT/badusb"

echo "--- removing existing payloads from the card's /badusb/ ---"
if ls "$MNT/badusb/"*.txt >/dev/null 2>&1; then
    for f in "$MNT/badusb/"*.txt; do echo "  deleting $(basename "$f")"; done
    rm -f "$MNT/badusb/"*.txt
else
    echo "  (none found)"
fi

echo "--- installing the master payload ---"
cp -v "$SRC"/*.txt "$MNT/badusb/"
sync
echo "---"
echo "payloads now on the card:"
ls -1 "$MNT/badusb/"*.txt
