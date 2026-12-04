#!/data/data/com.termux/files/usr/bin/bash

set -Ee

# ============================================================
# CONFIGURATION
# ============================================================

ROOTFSNAME="rootfs-name"
ROOTFSPATH="/data/data/com.termux/files/home/{rootfs}"
BB="/data/data/com.termux/files/usr/bin/busybox"

# ============================================================
# VALIDATION
# ============================================================

[ -x "$BB" ] || {
    echo "[ERROR] BusyBox not found: $BB"
    exit 1
}

[ -x "$ROOTFSPATH/bin/bash" ] || {
    echo "[ERROR] Debian rootfs not found: $ROOTFSPATH"
    exit 1
}

# ============================================================
# ROOT CHECK
# ============================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "[ERROR] Root privileges required."
    echo "[INFO] Run: tsu"
    echo "[INFO] Then: ./start_debian.sh"
    exit 1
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
    "$ROOTFSPATH/dev" \
    "$ROOTFSPATH/sys" \
    "$ROOTFSPATH/proc" \
    "$ROOTFSPATH/sdcard"

# Bind Android /dev first
mount_checked "$ROOTFSPATH/dev" \
    --bind /dev "$ROOTFSPATH/dev"

# Create mountpoints after /dev bind
mkdir -p \
    "$ROOTFSPATH/dev/pts" \
    "$ROOTFSPATH/dev/shm"

# System mounts
mount_checked "$ROOTFSPATH/sys" \
    -t sysfs sysfs "$ROOTFSPATH/sys"

mount_checked "$ROOTFSPATH/proc" \
    -t proc proc "$ROOTFSPATH/proc"

mount_checked "$ROOTFSPATH/dev/pts" \
    -t devpts devpts "$ROOTFSPATH/dev/pts"

mount_checked "$ROOTFSPATH/dev/shm" \
    -t tmpfs tmpfs "$ROOTFSPATH/dev/shm"

# Shared storage
if [ -d /sdcard ]; then
    mount_checked "$ROOTFSPATH/sdcard" \
        --bind /sdcard "$ROOTFSPATH/sdcard"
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
echo "[OK] "$ROOTFSNAME" mounts ready"
echo "[INFO] Entering "$ROOTFSNAME"..."
echo

exec "$BB" chroot "$ROOTFSPATH" /bin/bash -l
