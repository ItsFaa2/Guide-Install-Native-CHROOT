#!/data/data/com.termux/files/usr/bin/bash

ROOTFSNAME="rootfs-name"
ROOTFSPATH="/data/data/com.termux/files/home/{rootfs}"
BB="/data/data/com.termux/files/usr/bin/busybox"

if [ "$(id -u)" -ne 0 ]; then
    echo "[INFO] Requesting root..."
    exec su -c "sh '$0'"
fi

if [ ! -d "$ROOTFSPATH" ]; then
    echo "[ERROR] $ROOTFSNAME rootfs not found: $ROOTFSPATH"
    exit 1
fi

echo "[INFO] Unmounting $ROOTFSNAME..."

unmount_path() {
    TARGET="$1"

    if grep -Fq " $TARGET " /proc/mounts; then
        echo "[UNMOUNT] $TARGET"

        if "$BB" umount "$TARGET"; then
            echo "[OK] $TARGET"
        else
            echo "[ERROR] Failed: $TARGET"
        fi
    else
        echo "[SKIP] Not mounted: $TARGET"
    fi
}

# Unmount child mounts first
unmount_path "$ROOTFSPATH/dev/shm"
unmount_path "$ROOTFSPATH/dev/pts"
unmount_path "$ROOTFSPATH/sdcard"

# Unmount main bind mounts
unmount_path "$ROOTFSPATH/proc"
unmount_path "$ROOTFSPATH/sys"
unmount_path "$ROOTFSPATH/dev"

echo
echo "=== Remaining $ROOTFSNAME mounts ==="

grep -F "$ROOTFSPATH/" /proc/mounts || {
    echo "[OK] No remaining mounts"
}
