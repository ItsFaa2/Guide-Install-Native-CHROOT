#!/system/bin/sh

set -e

# ============================================================
# CONFIGURATION
# ============================================================

DEBIANPATH="rootfs-path"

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

[ -x "$DEBIANPATH/bin/bash" ] || {
    echo "[ERROR] Debian rootfs not found: $DEBIANPATH"
    exit 1
}

# ============================================================
# ROOT CHECK
# ============================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "[INFO] Requesting root..."
    exec "$SU" -c "exec /system/bin/sh '$0'"
fi

# ============================================================
# MOUNT HELPERS
# ============================================================

is_mounted() {
    awk -v path="$1" '
        $2 == path { found=1 }
        END { exit !found }
    ' /proc/mounts
}

mount_checked() {
    target="$1"
    shift

    if is_mounted "$target"; then
        echo "[SKIP] Already mounted: $target"
        return 0
    fi

    "$BB" mount "$@"

    if ! is_mounted "$target"; then
        echo "[ERROR] Mount failed: $target"
        exit 1
    fi

    echo "[OK] Mounted: $target"
}

# ============================================================
# MOUNT SETUP
# ============================================================

echo "[INFO] Preparing Debian Trixie..."

mkdir -p \
    "$DEBIANPATH/dev" \
    "$DEBIANPATH/sys" \
    "$DEBIANPATH/proc" \
    "$DEBIANPATH/sdcard"

# Bind Android /dev first
mount_checked "$DEBIANPATH/dev" \
    --bind /dev "$DEBIANPATH/dev"

# Create mountpoints after /dev bind
mkdir -p \
    "$DEBIANPATH/dev/pts" \
    "$DEBIANPATH/dev/shm"

# System mounts
mount_checked "$DEBIANPATH/sys" \
    -t sysfs sysfs "$DEBIANPATH/sys"

mount_checked "$DEBIANPATH/proc" \
    -t proc proc "$DEBIANPATH/proc"

mount_checked "$DEBIANPATH/dev/pts" \
    -t devpts devpts "$DEBIANPATH/dev/pts"

mount_checked "$DEBIANPATH/dev/shm" \
    -t tmpfs tmpfs "$DEBIANPATH/dev/shm"

# Shared storage
if [ -d /sdcard ]; then
    mount_checked "$DEBIANPATH/sdcard" \
        --bind /sdcard "$DEBIANPATH/sdcard"
fi

# ============================================================
# DEBIAN ENVIRONMENT
# ============================================================

unset LD_PRELOAD
unset LD_LIBRARY_PATH

export HOME="/root"
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# ============================================================
# START CHROOT
# ============================================================

echo
echo "[OK] Debian Trixie mounts ready"
echo "[INFO] Entering Debian Trixie..."
echo

exec "$BB" chroot "$DEBIANPATH" /bin/bash -l
