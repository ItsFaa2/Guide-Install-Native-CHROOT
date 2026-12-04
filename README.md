<p align="right">
  <strong>ID</strong> |
  <a href="README_EN.md">EN</a>
</p>

# Panduan Instalasi Native Linux CHROOT di Android

# Panduan Instalasi Native Linux CHROOT di Android

Panduan ini menjelaskan cara memasang dan menjalankan lingkungan Linux CHROOT secara native di Android menggunakan akses root.

CHROOT menjalankan userspace Linux secara langsung menggunakan kernel Android. Tidak memerlukan virtual machine maupun kernel Linux terpisah.

## Persyaratan

- Perangkat Android dengan akses root.
- Rootfs Linux yang sesuai dengan arsitektur perangkat.
- BusyBox dengan applet `mount`, `umount`, dan `chroot`.
- Ruang penyimpanan yang cukup untuk rootfs Linux.
- Terminal untuk menjalankan perintah.

## Memahami Lingkungan Shell

Repository ini menyediakan dua metode launcher:

1. **Native Android Root Shell** — menjalankan CHROOT langsung dari root shell Android menggunakan `su` dan BusyBox Android.
2. **Termux + tsu** — menjalankan CHROOT melalui Termux menggunakan `tsu` untuk mendapatkan akses root.

Kedua metode menggunakan script dan konfigurasi yang berbeda. Pilih metode sesuai lingkungan yang digunakan.

## 1. Menyiapkan Direktori Rootfs

Buat direktori untuk menyimpan rootfs Linux.

Contoh:

```sh
mkdir -p /path/to/debian
```

Ganti `/path/to/debian` dengan lokasi direktori rootfs yang diinginkan.

## 2. Mengunduh Rootfs Linux

Unduh rootfs sesuai arsitektur perangkat dan distribusi Linux yang ingin digunakan.

Contoh:

```sh
DISTRO="debian"

wget -c "ROOTFS_DOWNLOAD_URL" \
    -O "${DISTRO}_rootfs.tar.xz"
```

Ganti `ROOTFS_DOWNLOAD_URL` dengan URL unduhan rootfs yang sesuai.

## 3. Mengekstrak Rootfs

Ekstrak arsip rootfs ke direktori yang telah dibuat.

```sh
tar xpvf debian_rootfs.tar.xz \
    --numeric-owner \
    -C /path/to/debian
```

Pastikan proses ekstraksi berhasil. Rootfs seharusnya memiliki direktori seperti `/bin`, `/etc`, `/usr`, dan `/var`.

## 4. Mengunduh Launcher Script

Repository ini sudah menyediakan launcher script siap pakai. Kamu tidak perlu membuat script start dan stop secara manual.

Pilih salah satu metode berikut.

### Metode A: Native Android Root Shell

Gunakan metode ini jika kamu menjalankan perintah langsung dari root shell Android.

Unduh launcher script:

```sh
wget -O root_start_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/root_start_distro.sh"

wget -O root_stop_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/root_stop_distro.sh"
```

Berikan izin eksekusi:

```sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

**Konfigurasi kedua script sebelum digunakan.**

Sesuaikan variabel konfigurasi di dalam script:

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/path/to/debian"

SU="/path/to/native/su"
BB="/path/to/busybox"
```

Gunakan path yang benar sesuai perangkat Android kamu.

Launcher ini menggunakan `/system/bin/sh`, meminta akses root melalui `su` yang dikonfigurasi jika diperlukan, menyiapkan mount point, lalu masuk ke rootfs Linux.

Jalankan CHROOT:

```sh
./root_start_distro.sh
```

Untuk keluar dari lingkungan Linux:

```sh
exit
```

Setelah kembali ke root shell Android, hentikan CHROOT:

```sh
./root_stop_distro.sh
```

### Metode B: Termux + tsu

Gunakan metode ini jika ingin mengelola CHROOT melalui Termux.

Pertama, instal `tsu` di Termux:

```sh
pkg update
pkg install tsu
```

Alternatif menggunakan `apt` jika tersedia pada lingkungan Termux kamu:

```sh
apt update
apt install tsu
```

Unduh launcher script:

```sh
wget -O tsu_start_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/tsu_start_distro.sh"

wget -O tsu_stop_distro.sh \
    "https://raw.githubusercontent.com/ItsFaa2/Guide-Install-Native-CHROOT/refs/heads/main/launcher/tsu_stop_distro.sh"
```

Berikan izin eksekusi:

```sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

**Konfigurasi kedua script sebelum digunakan.**

Sesuaikan variabel berikut di dalam kedua script:

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

Sesuaikan `ROOTFSPATH` dengan lokasi rootfs sebenarnya. Pastikan `BB` menunjuk ke executable BusyBox yang terpasang di Termux.

Masuk ke root shell Termux:

```sh
tsu
```

Jalankan CHROOT:

```sh
./tsu_start_distro.sh
```

Untuk keluar dari lingkungan Linux:

```sh
exit
```

Setelah kembali ke shell Termux, jalankan script stop:

```sh
./tsu_stop_distro.sh
```

**Penting:** Launcher Termux menggunakan path khusus Termux dan interpreter Bash. Jangan menjalankannya sebagai launcher native Android root shell. Sebaliknya, launcher native Android dirancang untuk `/system/bin/sh` dan path `su`/BusyBox Android.

## 5. Mengonfigurasi Network dan Hosts

Setelah masuk ke lingkungan CHROOT, konfigurasi DNS jika rootfs belum memiliki konfigurasi resolver yang berfungsi.

Contoh:

```sh
echo "nameserver 8.8.8.8" > /etc/resolv.conf
```

Pastikan `/etc/hosts` memiliki entri localhost. Pertahankan entri lain yang sudah tersedia saat mengedit file tersebut.

Contoh entri:

```text
127.0.0.1 localhost
```

Uji koneksi jaringan:

```sh
ping -c 3 8.8.8.8
ping -c 3 deb.debian.org
```

## 6. Mengonfigurasi Android Groups

Beberapa aplikasi Linux dan operasi package manager mungkin memerlukan grup yang berkaitan dengan Android.

Contoh untuk Debian:

```sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
groupadd -g 1003 aid_graphics
```

Tambahkan grup yang diperlukan ke akun sistem jika dibutuhkan:

```sh
usermod -g 3003 -G 3003,3004 -a _apt
usermod -G 3003 -a root
```

GID dan konfigurasi akun dapat berbeda antarperangkat Android dan distribusi Linux. Periksa grup yang sudah tersedia sebelum membuat grup baru:

```sh
getent group
```

Hindari membuat grup duplikat atau menggunakan GID yang sudah terpakai.

## 7. Memperbarui Package Linux

Untuk distribusi berbasis Debian:

```sh
apt update
apt upgrade
```

Instal beberapa package yang berguna:

```sh
apt install nano vim net-tools sudo git
```

Ketersediaan package bergantung pada distribusi dan konfigurasi repository yang digunakan.

## 8. Membuat User Linux

Buat grup tambahan jika belum tersedia:

```sh
groupadd storage
groupadd wheel
```

Buat user baru:

```sh
useradd -m \
    -g users \
    -G wheel,audio,video,storage,aid_inet \
    -s /bin/bash \
    custom-user
```

Atur password user:

```sh
passwd custom-user
```

Ganti `custom-user` dengan username yang diinginkan.

Beberapa rootfs mungkin tidak memiliki semua grup di atas. Periksa ketersediaan grup sebelum membuat user.

## 9. Mengonfigurasi Sudo

Buka konfigurasi sudoers menggunakan:

```sh
visudo
```

Tambahkan konfigurasi berikut:

```sudoers
root ALL=(ALL:ALL) ALL
custom-user ALL=(ALL:ALL) ALL
```

Alternatifnya, buat file sudoers terpisah:

```sh
visudo -f /etc/sudoers.d/custom-user
```

Tambahkan izin user:

```sudoers
custom-user ALL=(ALL:ALL) ALL
```

Ganti `custom-user` dengan username yang sudah dibuat.

## 10. Keluar dan Menghentikan CHROOT

Keluar dari lingkungan Linux:

```sh
exit
```

Setelah kembali ke shell Android, jalankan script stop sesuai metode yang digunakan:

- Native Android Root Shell: `./root_stop_distro.sh`
- Termux + tsu: `./tsu_stop_distro.sh`

Script stop akan melepas mount point CHROOT, termasuk `/dev/shm`, `/dev/pts`, shared storage, `/proc`, `/sys`, dan `/dev`.

Pastikan sudah keluar dari CHROOT sebelum menjalankan script stop.

## Troubleshooting

### Permission denied

Pastikan launcher script memiliki izin eksekusi:

```sh
chmod +x *.sh
```

Periksa juga apakah shell yang digunakan sudah memiliki hak akses root.

### Native su not found

Launcher native Android memerlukan path executable `su` yang valid. Periksa variabel `SU` pada kedua script native root shell.

### BusyBox not found

Periksa variabel `BB` dan pastikan executable BusyBox tersedia:

```sh
ls -l /path/to/busybox
```

### Rootfs not found

Periksa variabel `ROOTFSPATH` pada launcher yang digunakan. Path harus menunjuk ke direktori rootfs hasil ekstraksi, bukan file arsip.

### Mount failed

Periksa hak akses root, dukungan mount pada BusyBox, dan apakah target mount point sudah ter-mount sebelumnya.

### set: unknown option

Gunakan launcher yang sesuai dengan lingkungan shell.

- Native Android menggunakan `/system/bin/sh`.
- Termux menggunakan Bash.

Jangan menjalankan script khusus Bash menggunakan `/system/bin/sh`.

### CHROOT tidak dapat mengakses jaringan

Periksa `/etc/resolv.conf`, `/etc/hosts`, serta konfigurasi permission dan grup Android yang diperlukan.

## Catatan

- CHROOT menggunakan kernel Android sebagai host kernel. CHROOT tidak menjalankan kernel Linux independen.
- Arsitektur rootfs harus sesuai dengan arsitektur yang didukung perangkat.
- Mount yang dibuat launcher bersifat runtime dan mungkin perlu dibuat ulang setelah Android reboot.
- Selalu keluar dari CHROOT sebelum menjalankan script stop.
- Gunakan metode launcher yang sesuai dengan lingkungan shell dan konfigurasi path.

## Repository

Source code dan launcher script:

https://github.com/ItsFaa2/Guide-Install-Native-CHROOT
