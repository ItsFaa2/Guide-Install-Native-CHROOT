# Guide: Install Native Linux CHROOT on Android

Panduan instalasi Linux distribution menggunakan **Native CHROOT** pada perangkat Android yang sudah memiliki akses root.

CHROOT memungkinkan userspace Linux berjalan langsung menggunakan kernel Android, tanpa menjalankan virtual machine atau emulator.

> [!IMPORTANT]
> CHROOT bukan virtual machine. Linux distribution akan menggunakan kernel Android yang sedang berjalan. Pastikan root access, arsitektur userspace, dan kernel perangkat kompatibel.

## Requirements

Pastikan perangkat memenuhi persyaratan berikut:

- Android device dengan root access (Magisk, KernelSU, APatch, atau solusi root kompatibel).
- BusyBox.
- Linux rootfs sesuai arsitektur perangkat.
- Ruang penyimpanan yang cukup.
- Akses internet untuk download rootfs dan package.

Periksa arsitektur perangkat:

```sh
uname -m
```

Contoh output:

```text
aarch64
```

Untuk perangkat ARM64, gunakan rootfs `arm64` atau `aarch64`, bukan `amd64`.

Periksa akses root:

```sh
id
```

Pastikan UID adalah `0`.

Periksa BusyBox:

```sh
command -v busybox
busybox
```

Sesuaikan path BusyBox dengan instalasi pada perangkat.

## Understanding the Shell Environment

Ada beberapa environment yang perlu dibedakan:

- **Android Shell:** Shell bawaan Android.
- **Android Root Shell:** Android shell dengan UID 0.
- **Termux:** Terminal environment Android.
- **Termux Root Shell:** Termux yang memperoleh root melalui `tsu` atau `su`.
- **Linux CHROOT:** Userspace Linux setelah masuk menggunakan `chroot`.

**Penting:** Jangan mencampur konfigurasi path, BusyBox, dan interpreter dari environment yang berbeda.

## 1. Prepare Rootfs Directory

Tentukan nama distribution dan buat direktori rootfs.

Contoh menggunakan Debian:

```sh
DISTRO="debian"
mkdir -p "$DISTRO"
```

Direktori tersebut akan menjadi root filesystem Linux.

Contoh struktur:

```text
debian/
├── bin/
├── boot/
├── dev/
├── etc/
├── home/
├── lib/
├── proc/
├── root/
├── run/
├── sbin/
├── sys/
├── tmp/
├── usr/
└── var/
```

Pilih lokasi penyimpanan yang memiliki ruang cukup dan dapat diakses oleh root shell.

## 2. Download Linux Rootfs

Download rootfs sesuai distribution, release, dan arsitektur perangkat.

```sh
wget -c https://example.com/url/rootfs.tar.xz \
    -O "${DISTRO}_rootfs.tar.xz"
```

Keterangan:

- `-c`: Melanjutkan download yang terputus.
- `-O`: Menentukan nama file output.
- `${DISTRO}`: Nama Linux distribution.

Gunakan URL rootfs yang sesuai dengan perangkat.

Periksa file hasil download:

```sh
ls -lh "${DISTRO}_rootfs.tar.xz"
```

## 3. Extract Rootfs

Pastikan direktori tujuan sudah tersedia:

```sh
mkdir -p "$DISTRO"
```

Extract rootfs:

```sh
tar xpvf "${DISTRO}_rootfs.tar.xz" \
    --numeric-owner \
    -C "$DISTRO"
```

Keterangan:

- `x`: Extract archive.
- `p`: Preserve permissions.
- `v`: Verbose output.
- `f`: Membaca archive dari file.
- `--numeric-owner`: Mempertahankan ownership berdasarkan UID/GID numerik.
- `-C`: Menentukan direktori tujuan.

Periksa hasil extract:

```sh
ls -la "$DISTRO"
```

Pastikan direktori seperti `bin`, `etc`, `usr`, dan `var` tersedia.

> [!NOTE]
> Perintah tersebut memerlukan implementasi `tar` yang mendukung opsi `--numeric-owner`.

## 4. Prepare Start and Stop Scripts

CHROOT membutuhkan proses mount sebelum masuk ke Linux environment dan proses unmount setelah keluar.

Siapkan dua file:

```text
start_debian.sh
stop_debian.sh
```

Nama file dapat disesuaikan dengan distribution:

```text
start_{linux-distro}.sh
stop_{linux-distro}.sh
```

### Create scripts manually

Gunakan editor `vi` atau `nano`:

```sh
vi start_debian.sh
```

atau:

```sh
nano start_debian.sh
```

Lakukan hal yang sama untuk `stop_debian.sh`.

### Download example scripts

Jika file contoh start dan stop tersedia di repository, download menggunakan URL raw GitHub:

```sh
wget -O start_debian.sh "<RAW_START_SCRIPT_URL>"
wget -O stop_debian.sh "<RAW_STOP_SCRIPT_URL>"
```

Ganti URL dengan lokasi file yang benar di repository.

### Script configuration

Sesuaikan konfigurasi pada kedua script dengan lokasi rootfs dan environment perangkat.

Contoh konfigurasi Android root shell:

```sh
DEBIANPATH="/path/to/debian"
SU="/system/bin/su"
BB="/system/xbin/busybox"
```

Jika menggunakan Termux, path BusyBox dan rootfs harus mengarah ke direktori Termux:

```sh
DEBIANPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

**Jangan mencampur konfigurasi Android root shell dengan konfigurasi Termux.**

### Shell compatibility

Android shell:

```sh
#!/system/bin/sh
```

Termux Bash:

```bash
#!/data/data/com.termux/files/usr/bin/bash
```

Jika menggunakan `/system/bin/sh`, jangan menggunakan opsi Bash yang tidak didukung oleh shell Android.

Contohnya, `set -Ee` dapat menghasilkan error:

```text
set: -E: unknown option
```

Gunakan `set -e` jika membutuhkan exit-on-error dan kompatibel dengan shell yang digunakan.

### Script permissions

Berikan permission executable:

```sh
chmod +x start_debian.sh stop_debian.sh
```

## 5. Enter Linux CHROOT

Setelah rootfs dan script siap, jalankan script start.

Menggunakan `sh`:

```sh
sh start_debian.sh
```

Atau menggunakan executable permission:

```sh
./start_debian.sh
```

Script start bertugas menyiapkan mountpoint dan memasang filesystem yang dibutuhkan sebelum menjalankan `chroot`.

Mount yang umumnya diperlukan:

- `/dev`
- `/dev/pts`
- `/dev/shm`
- `/proc`
- `/sys`
- `/sdcard` (opsional, untuk shared Android storage)

Contoh hasil ketika berhasil masuk:

```text
root@debian:~#
```

Periksa environment:

```sh
uname -m
id
cat /etc/os-release
```

> [!IMPORTANT]
> Kernel yang ditampilkan tetap kernel Android. CHROOT hanya mengganti root filesystem dan userspace process environment.

## 6. Configure Network and Hosts

Jalankan command berikut **di dalam Linux CHROOT**.

Atur DNS:

```sh
echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

Atur hostname resolution:

```sh
echo "127.0.0.1 localhost" > /etc/hosts
```

Periksa konfigurasi:

```sh
cat /etc/resolv.conf
cat /etc/hosts
```

Jika DNS tidak berfungsi, periksa konektivitas Android host dan konfigurasi DNS yang digunakan.

## 7. Configure Android Groups

Beberapa group Android dapat diperlukan oleh userspace Linux untuk kompatibilitas akses jaringan dan resource tertentu.

Jalankan di dalam CHROOT sebagai root.

Buat group:

```sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
groupadd -g 1003 aid_graphics
```

Atur group untuk `_apt`:

```sh
usermod -g 3003 -G 3003,3004 -a _apt
```

Atur group untuk root:

```sh
usermod -G 3003 -a root
```

> [!WARNING]
> Jika group sudah tersedia, `groupadd` akan menghasilkan error. Periksa terlebih dahulu menggunakan `getent group <nama-group>` dan pastikan GID tidak bertabrakan dengan group lain.

## 8. Update Linux Packages

Update package repository:

```sh
apt update
```

Upgrade package:

```sh
apt upgrade
```

Install essential packages:

```sh
apt install nano vim net-tools sudo git
```

Package yang diinstall:

- `nano`: Terminal text editor.
- `vim`: Advanced text editor.
- `net-tools`: Network utilities.
- `sudo`: Privilege escalation.
- `git`: Version control.

## 9. Create a Custom User

Selain root, disarankan membuat user biasa untuk penggunaan sehari-hari.

Buat group tambahan:

```sh
groupadd storage
groupadd wheel
```

Jika diperlukan, pastikan group `audio` dan `video` juga tersedia.

Buat custom user:

```sh
useradd -m \
    -g users \
    -G wheel,audio,video,storage,aid_inet \
    -s /bin/bash \
    {custom-user}
```

Ganti `{custom-user}` dengan username yang diinginkan.

Contoh:

```sh
useradd -m \
    -g users \
    -G wheel,audio,video,storage,aid_inet \
    -s /bin/bash \
    developer
```

Atur password:

```sh
passwd developer
```

Periksa user:

```sh
id developer
```

Periksa home directory:

```sh
ls -la /home/developer
```

## 10. Configure Sudo

Agar custom user dapat menjalankan command dengan privilege root, konfigurasi sudo diperlukan.

### Recommended: visudo

Jalankan:

```sh
visudo
```

Tambahkan baris berikut di bawah konfigurasi root:

```sudoers
root ALL=(ALL:ALL) ALL
{custom-user} ALL=(ALL:ALL) ALL
```

Contoh:

```sudoers
root ALL=(ALL:ALL) ALL
developer ALL=(ALL:ALL) ALL
```

Simpan konfigurasi dan keluar dari editor.

### Alternative: sudoers.d

Buat konfigurasi terpisah:

```sh
visudo -f /etc/sudoers.d/custom-user
```

Isi:

```sudoers
developer ALL=(ALL:ALL) ALL
```

Pastikan permission:

```sh
chmod 0440 /etc/sudoers.d/custom-user
```

Periksa konfigurasi:

```sh
visudo -c
```

Tes sudo menggunakan custom user:

```sh
su - developer
sudo id
```

Jika berhasil, output `id` akan menunjukkan UID `0`.

## 11. Exit and Stop CHROOT

Keluar dari Linux CHROOT:

```sh
exit
```

Setelah keluar, jalankan script stop dari Android root shell:

```sh
sh stop_debian.sh
```

Atau:

```sh
./stop_debian.sh
```

Script stop bertugas melepas mount yang sebelumnya dibuat oleh script start.

Urutan unmount harus dimulai dari mount terdalam:

1. `/dev/shm`
2. `/dev/pts`
3. `/sdcard`
4. `/proc`
5. `/sys`
6. `/dev`

Periksa mount yang masih aktif:

```sh
grep "debian/" /proc/mounts
```

Jika tidak ada output, tidak ada mount yang tersisa pada path tersebut.

> [!WARNING]
> Jangan menghapus direktori rootfs ketika masih ada mount aktif di dalamnya. Pastikan seluruh proses CHROOT sudah keluar dan mount telah dilepas.

## Troubleshooting

### `Permission denied`

Penyebab umum:
- Script tidak memiliki permission executable.
- Command mount atau chroot tidak dijalankan dengan root.
- Filesystem atau direktori tidak memiliki permission yang sesuai.

Solusi:

```sh
chmod +x start_debian.sh stop_debian.sh
id
```

### `set: -E: unknown option`

Penyebab: script menggunakan opsi Bash pada interpreter yang bukan Bash.

Periksa baris:

```sh
set -Ee
```

Jika script menggunakan `/system/bin/sh`, ganti menjadi:

```sh
set -e
```

### `No such file or directory`

Periksa:
- Lokasi rootfs.
- Nilai `DEBIANPATH`.
- Keberadaan `/bin/bash`.
- Arsitektur rootfs.

Contoh:

```sh
ls -la /path/to/debian
ls -l /path/to/debian/bin/bash
```

### `Mount failed`

Periksa:
- Root access.
- BusyBox path.
- Mountpoint.
- Status mount sebelumnya.

Periksa mount aktif:

```sh
cat /proc/mounts
```

### DNS resolution failed

Periksa:

```sh
cat /etc/resolv.conf
```

Tes resolusi domain:

```sh
getent hosts deb.debian.org
```

Jika gagal, periksa DNS dan konektivitas dari Android host.

### `groupadd: group already exists`

Group tersebut sudah tersedia. Periksa:

```sh
getent group aid_inet
getent group aid_net_raw
getent group aid_graphics
```

Jangan membuat group dengan GID yang bertabrakan.

## Notes

- Gunakan rootfs yang sesuai dengan arsitektur perangkat.
- CHROOT menggunakan kernel Android host.
- Mount `/dev`, `/proc`, `/sys`, dan mount lainnya merupakan mount runtime.
- Mount tidak otomatis bertahan setelah perangkat reboot.
- Jalankan script start kembali setelah reboot.
- Jangan mencampur path BusyBox, rootfs, dan interpreter dari environment yang berbeda.
- Selalu jalankan script stop setelah selesai menggunakan CHROOT.

## Repository

**Guide-Install-Native-CHROOT**

https://github.com/ItsFaa2/Guide-Install-Native-CHROOT
