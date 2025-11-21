#!/bin/bash

set -e

# Переключаем пользователя и продолжаем выполнение
if [ "$(whoami)" != "root" ]; then

    exec sudo -E env "PATH=$PATH" bash "$0" "$@"
    exit 0
fi

ROOTFS_SIZE_MB=$2

# Check if a Variable Is a Number
if [[ ! $ROOTFS_SIZE_MB =~ ^[0-9]+$ ]]; then
    echo "ROOTFS_SIZE_MB = $ROOTFS_SIZE_MB"
    echo "BR2_ROOTFS_POST_SCRIPT_ARGS: first arg is not a number"
    exit -1
fi

################################################################################
# Random PARTUUID
BUSYBOX_PARTUUID=$(cat /proc/sys/kernel/random/uuid)
DEBIAN_PARTUUID=$(cat /proc/sys/kernel/random/uuid)
BOOT_PARTUUID=$(cat /proc/sys/kernel/random/uuid)

################################################################################
# Image filename by defconfig
eval $(cat ${BR2_CONFIG} | grep BR2_DEFCONFIG)
DEFCONFIG=$(basename ${BR2_DEFCONFIG})
IMAGE_NAME=${DEFCONFIG%_defconfig}

################################################################################
EXTLINUX_TEMPLATE="\
TIMEOUT 30
DEFAULT Debian
MENU TITLE Boot menu

LABEL busybox
    MENU LABEL busybox
    kernel /Image
    fdtdir /dtb
    # fdtoverlays /dtb/atb/
    append root=PARTUUID=$BUSYBOX_PARTUUID rootfstype=ext4 rw rootwait

LABEL Debian
    MENU LABEL Debian
    kernel /Image
    fdtdir /dtb
    # fdtoverlays /dtb/atb/
    append root=PARTUUID=$DEBIAN_PARTUUID rootfstype=ext4 rw rootwait
"

GENIMAGE_TEMPLATE="\
image boot.vfat {
    vfat {
        label = \"boot\"
        files = {
            \"extlinux\",
            \"dtb\",
            \"Image\",
        }
    }
    size = 100M
}

image sd_emmc_$IMAGE_NAME.img {

    hdimage {
        partition-table-type = \"gpt\"
        gpt-location = 1M
    }

    partition boot {
        in-partition-table = true
        partition-uuid = "$BOOT_PARTUUID"
        image = \"boot.vfat\"
        offset = 32M
    }

    partition busybox {
        in-partition-table = true
        partition-type-uuid = L
        partition-uuid = "$BUSYBOX_PARTUUID"
        image = \"rootfs.ext2\"
    }

    partition Debian {
        in-partition-table = true
        partition-type-uuid = L
        partition-uuid = "$DEBIAN_PARTUUID"
        image = \"debian_12.ext4\"
    }
}
"

EXPAND_ROOTFS_SCRIPT="\
#!/bin/bash

set -e

ROOT_DEV=\$(findmnt -n -o SOURCE /)
BLKDEV=\"/dev/\$(lsblk -ndo PKNAME \$ROOT_DEV)\"

/usr/sbin/parted -s -a opt -f \$BLKDEV \"resizepart 3 100%%\"
/usr/sbin/resize2fs \$ROOT_DEV
"

################################################################################
# Prepare folders
rm   -rf $BINARIES_DIR/tmp
mkdir -p $BINARIES_DIR/tmp/rootpath \
         $BINARIES_DIR/tmp/tmppath \
         $BINARIES_DIR/tmp/rootfs \
         $BINARIES_DIR/tmp/inputpath/dtb/atb \
         $BINARIES_DIR/tmp/inputpath/extlinux

################################################################################
# Generate files
printf "$GENIMAGE_TEMPLATE" > $BINARIES_DIR/tmp/genimage.cfg
printf "$EXTLINUX_TEMPLATE" > $BINARIES_DIR/tmp/inputpath/extlinux/extlinux.conf

################################################################################
# Copy files
cp $BINARIES_DIR/*.dtb $BINARIES_DIR/tmp/inputpath/dtb/atb/
cp $BINARIES_DIR/*.dtbo $BINARIES_DIR/tmp/inputpath/dtb/atb/ || true
cp $BINARIES_DIR/Image $BINARIES_DIR/tmp/inputpath/
cp $BINARIES_DIR/rootfs.ext2 $BINARIES_DIR/tmp/inputpath/

################################################################################
# Generate rootfs.ext4
ROOTFS_TAR_GZ=$BR2_EXTERNAL_ATB_TREE_PATH/board/common/rootfs/debian_12_arm64.tar.gz

dd if=/dev/zero of=$BINARIES_DIR/tmp/inputpath/debian_12.ext4 bs=1M count=$ROOTFS_SIZE_MB; sync
tar -xf $ROOTFS_TAR_GZ -C $BINARIES_DIR/tmp/rootfs
cp -rf $TARGET_DIR/lib/modules $BINARIES_DIR/tmp/rootfs/usr/lib/
printf "$EXPAND_ROOTFS_SCRIPT" > $BINARIES_DIR/tmp/rootfs/root/expand_rootfs.sh
chmod +x $BINARIES_DIR/tmp/rootfs/root/expand_rootfs.sh
echo "PARTUUID=$BOOT_PARTUUID /boot vfat defaults 0 2" >> $BINARIES_DIR/tmp/rootfs/etc/fstab
mkfs.ext4 $BINARIES_DIR/tmp/inputpath/debian_12.ext4 -L "Debian 12" -d $BINARIES_DIR/tmp/rootfs

################################################################################
# Generate Image
genimage --rootpath $BINARIES_DIR/tmp/rootpath \
         --tmppath $BINARIES_DIR/tmp/tmppath \
         --inputpath $BINARIES_DIR/tmp/inputpath \
         --outputpath $BINARIES_DIR \
         --config $BINARIES_DIR/tmp/genimage.cfg

################################################################################
printf "\n\n"
printf "################################\n"
printf "# BUILD COMPLETED SUCCESSFULLY #\n"
printf "################################\n"
printf "\n\n"
################################################################################
