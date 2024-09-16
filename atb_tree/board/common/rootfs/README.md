# Description of files

### debian_12_arm64.tar.gz

Archive created using the following commands:
```bash
TMP_DIR=tmp
OUTPUT_FILE=debian_12_arm64.tar.gz

mkdir  $TMP_DIR
debootstrap --foreign --arch arm64 bookworm $TMP_DIR http://ftp.debian.org/debian

cp /usr/bin/qemu-aarch64-static $TMP_DIR/usr/bin
LANG=C.UTF-8 chroot $TMP_DIR qemu-aarch64-static /bin/bash

/debootstrap/debootstrap --second-stage

echo "root:root" | chpasswd
echo "Debian" > /etc/hostname
echo "nameserver 8.8.8.8" > /etc/resolv.conf

useradd --shell /bin/bash --create-home user
echo "user:user" | chpasswd
usermod -a -G sudo user

echo "deb http://deb.debian.org/debian bookworm main contrib non-free non-free-firmware" > /etc/apt/sources.list
apt update

tasksel install standard
apt -y install htop net-tools network-manager rfkill bluez firmware-atheros usbutils parted curl sudo
exit

rm $TMP_DIR/usr/bin/qemu-aarch64-static

tar -czf $OUTPUT_FILE -C $TMP_DIR .

rm -rf $TMP_DIR
```
