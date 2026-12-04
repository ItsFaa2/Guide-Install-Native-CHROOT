# Linux Distribution RootFS List

A collection of Linux distributions that provide downloadable root filesystem (RootFS) archives for native Linux CHROOT environments.

This list focuses on distributions with ARM64 (`aarch64`) availability, while also documenting other supported architectures where applicable.

## RootFS Sources

| Source | Description |
|---|---|
| [Linux Containers Image Server](https://images.linuxcontainers.org/) | Community-built rootfs images for multiple Linux distributions and architectures |
| [Alpine Linux Downloads](https://www.alpinelinux.org/downloads/) | Official Alpine Mini Root Filesystem |
| [Void Linux Downloads](https://voidlinux.org/download/) | Official Void Linux rootfs tarballs |
| [PRoot Distro](https://github.com/termux/proot-distro) | Rootfs distribution catalog commonly used with Termux |

## Available Distributions

The following distributions have ARM64 images listed on the Linux Containers Image Server.

| Distribution | ARM64 | RootFS Source |
|---|:---:|---|
| [AlmaLinux](https://almalinux.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Alpine Linux](https://alpinelinux.org/) | Yes | [Official Mini RootFS](https://www.alpinelinux.org/downloads/) / [LXC Images](https://images.linuxcontainers.org/) |
| [Arch Linux](https://archlinux.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [CentOS Stream](https://www.centos.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Debian](https://www.debian.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Devuan](https://www.devuan.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Fedora](https://fedoraproject.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Gentoo](https://www.gentoo.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Kali Linux](https://www.kali.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [NixOS](https://nixos.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [openEuler](https://www.openeuler.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [openSUSE](https://www.opensuse.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [OpenWrt](https://openwrt.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Oracle Linux](https://www.oracle.com/linux/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Rocky Linux](https://rockylinux.org/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Ubuntu](https://ubuntu.com/) | Yes | [LXC Images](https://images.linuxcontainers.org/) |
| [Void Linux](https://voidlinux.org/) | Yes | [Official RootFS](https://voidlinux.org/download/) / [LXC Images](https://images.linuxcontainers.org/) |

## Other Available RootFS Images

These are additional images found in the LXC catalog. They are not all suitable for every Android CHROOT environment.

| Image | Architecture |
|---|---|
| [BusyBox](https://busybox.net/) | ARM64, AMD64 |
| [Linux Mint](https://linuxmint.com/) | AMD64 |
| [Slackware](https://www.slackware.com/) | AMD64 |

## Downloading RootFS from Linux Containers

Linux Containers publishes rootfs archives in a directory structure similar to:

```text
https://images.linuxcontainers.org/images/<distribution>/<release>/<architecture>/<variant>/<build-date>/
```

Example for Debian Trixie ARM64:

```text
https://images.linuxcontainers.org/images/debian/trixie/arm64/default/
```

Look for the following files:

- `rootfs.tar.xz` — Root filesystem archive.
- `rootfs.tar.xz.sha256` — SHA256 checksum, when provided.
- `metadata.yaml` — Image metadata, when provided.

The build-date directory changes as new images are published. Browse the image server to find the latest available build.

## Architecture Reference

| Architecture | Description |
|---|---|
| `arm64` / `aarch64` | 64-bit ARM |
| `armhf` | 32-bit ARM hard-float |
| `armv7l` | 32-bit ARMv7 |
| `amd64` / `x86_64` | 64-bit x86 |
| `i386` / `i686` | 32-bit x86 |

**Android ARM64 devices should generally use `arm64` / `aarch64` rootfs images.** Do not select an image solely because its filename contains `arm`; verify its actual architecture.

## Important Notes

- Not every Linux distribution provides an official, ready-to-extract rootfs archive.
- Linux Containers images are community-built container images, not necessarily official distribution releases.
- LXC rootfs images are not guaranteed to work directly in Android CHROOT.
- Some distributions require additional configuration after extraction.
- Systemd-based distributions may require adjustments because Android does not provide a conventional Linux init environment.
- Check available disk space before extracting large rootfs archives.
- Verify checksums or signatures whenever the source provides them.
- Availability, release versions, and architectures may change over time.

## References

- [Linux Containers Image Server](https://images.linuxcontainers.org/)
- [Alpine Linux Downloads](https://www.alpinelinux.org/downloads/)
- [Void Linux Downloads](https://voidlinux.org/download/)
- [PRoot Distro Repository](https://github.com/termux/proot-distro)

---

*Last checked: 2026-12-04*
