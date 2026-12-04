#!/system/bin/sh

ROOTFSNAME="rootfs-name"
ROOTFSPATH="rootfs-path"

SU="superuser-path"
BB="busybox-path"

# ============================================================
# VALIDATION
# ============================================================

[ -x "$SU" ] || {
    echo "[ERROR] Native su not found: $SU"
    exit 1
}

[ -x "$BB" ] || {
    echo "[ERROR] Native BusyBox not found: $BB"
    exit 1
}

[ -d "$ROOTFSPATH" ] || {
    echo "[ERROR] $ROOTFSNAME rootfs not found: $ROOTFSPATH"
    exit 1
}

# ============================================================
# ROOT CHECK
# ============================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "[INFO] Requesting root..."
    exec "$SU" -c "exec /system/bin/sh '$0'"
fi

if [ ! -d "$ROOTFSPATH" ]; then
    echo "[ERROR] $ROOTFSNAME rootfs not found: $ROOTFSPATH"
    exit 1
fi

echo "[INFO] Unmounting $ROOTFSNAME..."

unmount_path() {
    TARGET="$1"

    if "$BB" grep -Fq " $TARGET " /proc/mounts; then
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

"$BB" grep -F "$ROOTFSPATH/" /proc/mounts || {
    echo "[OK] No remaining mounts"
}
