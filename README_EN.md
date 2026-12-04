<p align="right">
  <a href="README.md">ID</a> |
  <strong>EN</strong>
</p>

# Guide: Install Native Linux CHROOT on Android

This guide explains how to install and run a native Linux CHROOT environment on Android using root access.

CHROOT runs a Linux userspace directly on the Android host kernel. It does not require a virtual machine or a separate Linux kernel.

## Requirements

- Android device with root access.
- ARM64-compatible Linux rootfs (or the architecture matching your device).
- BusyBox with `mount`, `umount`, and `chroot` applets.
- Sufficient storage for the Linux rootfs.
- A terminal environment to execute commands.

## Understanding the Shell Environment

This repository provides two launcher methods:

1. **Native Android root shell** — runs from an Android root shell and uses the device's native `su` and BusyBox paths.
2. **Termux + tsu** — runs from Termux after installing `tsu` and entering its root shell.

These methods use different launcher scripts and configuration paths. Choose the method that matches your environment.

## 1. Prepare Rootfs Directory

Create a directory for your Linux rootfs.

Example:

```sh
mkdir -p /path/to/debian
```

Replace `/path/to/debian` with the actual directory where you want to store the rootfs.

## 2. Download Linux Rootfs

Download a rootfs that matches your device architecture and desired Linux distribution.

Example:

```sh
DISTRO="debian"

wget -c "ROOTFS_DOWNLOAD_URL" \
    -O "${DISTRO}_rootfs.tar.xz"
```

Replace `ROOTFS_DOWNLOAD_URL` with the actual rootfs download URL.

## 3. Extract Rootfs

Extract the downloaded archive into the rootfs directory.

```sh
tar xpvf debian_rootfs.tar.xz \
    --numeric-owner \
    -C /path/to/debian
```

Make sure the extraction completes successfully and that the rootfs contains directories such as `/bin`, `/etc`, `/usr`, and `/var`.

## 4. Download Launcher Scripts

Pre-made launcher scripts are available in this repository. You do not need to write the start and stop scripts manually.

Choose one of the following methods.

### Method A: Native Android Root Shell

Use this method when executing commands directly from an Android root shell.

Download the launcher scripts:

```sh
wget -O root_start_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/root_start_distro.sh"

wget -O root_stop_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/root_stop_distro.sh"
```

Make them executable:

```sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

**Configure both scripts before running them.**

Open the scripts and update these configuration variables:

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/path/to/debian"

SU="/path/to/native/su"
BB="/path/to/busybox"
```

Use the actual paths available on your Android device.

The launcher uses Android's `/system/bin/sh`, requests root through the configured native `su` when necessary, prepares the required mount points, and enters the Linux rootfs.

Start CHROOT:

```sh
./root_start_distro.sh
```

Exit the Linux shell with:

```sh
exit
```

Stop CHROOT from the Android root shell:

```sh
./root_stop_distro.sh
```

### Method B: Termux + tsu

Use this method when managing CHROOT from Termux.

First, install `tsu` in Termux:

```sh
pkg update
pkg install tsu
```

Alternatively, use `apt` if that is your configured package command:

```sh
apt update
apt install tsu
```

Download the Termux launcher scripts:

```sh
wget -O tsu_start_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/tsu_start_distro.sh"

wget -O tsu_stop_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/tsu_stop_distro.sh"
```

Make them executable:

```sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

**Configure both scripts before running them.**

Update the following variables in both scripts:

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

Adjust `ROOTFSPATH` to match the actual location of your rootfs. Make sure the BusyBox path points to the executable installed in Termux.

Enter the Termux root shell:

```sh
tsu
```

Start CHROOT:

```sh
./tsu_start_distro.sh
```

Exit the Linux shell:

```sh
exit
```

Return to the normal Termux shell if necessary, then stop CHROOT:

```sh
./tsu_stop_distro.sh
```

**Important:** The Termux launcher scripts use Termux-specific paths and a Bash interpreter. Do not use them as native Android root-shell scripts. Likewise, the native root-shell scripts are designed for Android's `/system/bin/sh` and native `su`/BusyBox paths.

## 5. Configure Network and Hosts

After entering the Linux CHROOT, configure DNS if your rootfs does not already have a working resolver configuration.

Example:

```sh
echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

Ensure `/etc/hosts` contains a localhost entry. Preserve existing entries when editing the file.

Example entry:

```text
127.0.0.1 localhost
```

Test network connectivity:

```sh
ping -c 3 8.8.8.8
ping -c 3 deb.debian.org
```

## 6. Configure Android Groups

Some Linux applications and package operations may require Android-related groups.

Example for Debian:

```sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
groupadd -g 1003 aid_graphics
```

Add the relevant groups to system accounts when required:

```sh
usermod -g 3003 -G 3003,3004 -a _apt
usermod -G 3003 -a root
```

Group IDs and account configuration can vary between Android devices and Linux distributions. Check existing groups before creating them:

```sh
getent group
```

Do not create duplicate groups or overwrite existing group IDs.

## 7. Update Linux Packages

For Debian-based distributions:

```sh
apt update
apt upgrade
```

Install useful packages:

```sh
apt install nano vim net-tools sudo git
```

Package availability depends on the selected distribution and repository configuration.

## 8. Create a Custom User

Create additional groups if they do not already exist:

```sh
groupadd storage
groupadd wheel
```

Create a user:

```sh
useradd -m \
    -g users \
    -G wheel,audio,video,storage,aid_inet \
    -s /bin/bash \
    custom-user
```

Set the user's password:

```sh
passwd custom-user
```

Replace `custom-user` with your preferred Linux username.

Some rootfs images may not include every group shown above. Check group availability before creating the user.

## 9. Configure Sudo

Open the sudoers configuration safely:

```sh
visudo
```

Add the following entries:

```sudoers
root ALL=(ALL:ALL) ALL
custom-user ALL=(ALL:ALL) ALL
```

Alternatively, create a separate sudoers file:

```sh
visudo -f /etc/sudoers.d/custom-user
```

Add the user permission:

```sudoers
custom-user ALL=(ALL:ALL) ALL
```

Replace `custom-user` with the username created earlier.

## 10. Exit and Stop CHROOT

Exit the Linux environment:

```sh
exit
```

After returning to the Android shell, execute the matching stop script:

- Native Android root shell: `./root_stop_distro.sh`
- Termux: `./tsu_stop_distro.sh`

The stop scripts unmount the CHROOT mount points, including `/dev/shm`, `/dev/pts`, shared storage, `/proc`, `/sys`, and `/dev`.

Run the matching stop script after leaving CHROOT to clean up the mounts.

## Troubleshooting

### `Permission denied`

Make sure the launcher scripts are executable:

```sh
chmod +x *.sh
```

Also verify that the selected shell has the required root privileges.

### `Native su not found`

The native root-shell launcher requires a valid executable `su` path. Check the `SU` variable in both native root-shell scripts.

### `BusyBox not found`

Check the `BB` variable and verify that the configured BusyBox executable exists:

```sh
ls -l /path/to/busybox
```

### `rootfs not found`

Check the `ROOTFSPATH` variable in the selected launcher scripts. The path must point to the extracted rootfs directory, not the archive.

### `Mount failed`

Verify root permissions, BusyBox mount support, and whether the target mount point is already mounted.

### `set: unknown option`

Use the launcher designed for the current shell environment. The native Android launcher uses `/system/bin/sh`; the Termux launcher uses Bash.

Do not run a Bash-specific script with Android's `/system/bin/sh`.

### CHROOT cannot access the network

Check `/etc/resolv.conf`, `/etc/hosts`, and the Android network permissions/groups required by your setup.

## Notes

- CHROOT shares the Android host kernel. It does not boot an independent Linux kernel.
- The Linux rootfs architecture must match the device's supported architecture.
- Mounts created by the launcher are runtime mounts. They may need to be recreated after an Android reboot.
- Always exit CHROOT before running its stop script.
- Use the launcher method that matches the shell environment and configured paths.

## Repository

Source code and launcher scripts:

https://github.com/ItsFaa2/Guide-Install-Native-CHROOT
