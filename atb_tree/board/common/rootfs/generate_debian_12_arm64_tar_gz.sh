#!/bin/bash

set -e

OUTPUT_FILE=$1
OUTPUT_FILE_DIR=$(dirname $OUTPUT_FILE)

################################################################################
TARGET_SCRIPT="\
#!/bin/bash

set -e

/debootstrap/debootstrap --second-stage

echo \"root:root\" | chpasswd
echo \"Debian\" > /etc/hostname
echo \"nameserver 8.8.8.8\" > /etc/resolv.conf

echo \"deb http://deb.debian.org/debian bookworm main contrib non-free non-free-firmware\" > /etc/apt/sources.list
apt update

tasksel install standard
apt -y install htop net-tools network-manager rfkill bluez firmware-atheros
"
################################################################################

# check if file exist
if [ ! -f $OUTPUT_FILE ]; then

    TMP_DIR="$OUTPUT_FILE_DIR/tmp_$RANDOM"

    rm -rf $TMP_DIR
    mkdir  $TMP_DIR

    debootstrap --foreign --arch arm64 bookworm $TMP_DIR http://ftp.debian.org/debian

    printf "$TARGET_SCRIPT" > $TMP_DIR/target_script.sh
    chmod +x $TMP_DIR/target_script.sh

    cp /usr/bin/qemu-aarch64-static $TMP_DIR/usr/bin
    LANG=C.UTF-8 chroot $TMP_DIR qemu-aarch64-static /bin/bash /target_script.sh

    rm $TMP_DIR/usr/bin/qemu-aarch64-static
    rm $TMP_DIR/target_script.sh

    tar -czf $OUTPUT_FILE -C $TMP_DIR .

    rm -rf $TMP_DIR
fi

################################################################################
