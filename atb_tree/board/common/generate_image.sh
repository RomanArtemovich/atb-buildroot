#!/bin/bash

set -e

################################################################################
# Random PARTUUID
BUSYBOX_PARTUUID=$(cat /proc/sys/kernel/random/uuid)
DEBIAN_PARTUUID=$(cat /proc/sys/kernel/random/uuid)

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
    fdt /dtb
    append root=PARTUUID=$BUSYBOX_PARTUUID rootfstype=ext4 rw rootwait

LABEL Debian
    MENU LABEL Debian
    kernel /Image
    fdt /dtb
    append root=PARTUUID=$DEBIAN_PARTUUID rootfstype=ext4 rw rootwait
"

GENIMAGE_TEMPLATE="\
image boot_image {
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

    partition rk0-boot {
        in-partition-table = false
        image = "idbloader.img"
        offset = 32k
    }

    hdimage {
        partition-table-type = \"gpt\"
        gpt-location = 1M
    }

    partition rk1-boot {
        in-partition-table = false
        image = \"u-boot.itb\"
        offset = 8M
    }

    partition boot {
        in-partition-table = true
        image = \"boot_image\"
        offset = 10M
    }

    partition busybox {
        in-partition-table = true
        partition-type-uuid = L
        partition-uuid = $BUSYBOX_PARTUUID
        image = \"rootfs.ext2\"
    }

    partition Debian {
        in-partition-table = true
        partition-type-uuid = L
        partition-uuid = $DEBIAN_PARTUUID
        image = \"debian_12.ext4\"
    }
}
"

EXPAND_ROOTFS_SCRIPT="\
#!/bin/bash

set -e

echo \"Expand Debian partition to entire disk\"
echo \"\"
echo \"Where is the system?\"
echo \"0. eMMC\"
echo \"1. SD card\"
read -p \"Enter number: \" BLK

if [ \${BLK} -ne 0 ] && [ \${BLK} -ne 1 ]; then
    echo \"Enter only 0 or 1\"
    exit
fi

if [ ! -b /dev/mmcblk\${BLK}p3 ]; then
    echo \"Device /dev/mmcblk\${BLK}p3 not found\"
    exit
fi

parted -s -a opt -f /dev/mmcblk\${BLK} \"resizepart 3 100%%\"
resize2fs /dev/mmcblk\${BLK}p3
"

################################################################################
# Prepare folders
rm   -rf $BINARIES_DIR/tmp
mkdir -p $BINARIES_DIR/tmp/rootpath \
         $BINARIES_DIR/tmp/tmppath \
         $BINARIES_DIR/tmp/rootfs \
         $BINARIES_DIR/tmp/inputpath/extlinux

################################################################################
# Generate files
printf "$GENIMAGE_TEMPLATE" > $BINARIES_DIR/tmp/genimage.cfg
printf "$EXTLINUX_TEMPLATE" > $BINARIES_DIR/tmp/inputpath/extlinux/extlinux.conf

################################################################################
# Copy files
cp $BINARIES_DIR/*.dtb $BINARIES_DIR/tmp/inputpath/dtb
cp $BINARIES_DIR/idbloader.img $BINARIES_DIR/tmp/inputpath/
cp $BINARIES_DIR/u-boot.itb $BINARIES_DIR/tmp/inputpath/
cp $BINARIES_DIR/Image $BINARIES_DIR/tmp/inputpath/
cp $BINARIES_DIR/rootfs.ext2 $BINARIES_DIR/tmp/inputpath/

################################################################################
# Generate rootfs.ext4
ROOTFS_TAR_GZ=$BR2_EXTERNAL_ATB_TREE_PATH/board/common/rootfs/debian_12_arm64.tar.gz

dd if=/dev/zero of=$BINARIES_DIR/tmp/inputpath/debian_12.ext4 bs=1G count=1; sync
tar -xf $ROOTFS_TAR_GZ -C $BINARIES_DIR/tmp/rootfs
cp -rf $TARGET_DIR/lib/modules $BINARIES_DIR/tmp/rootfs/usr/lib/
printf "$EXPAND_ROOTFS_SCRIPT" > $BINARIES_DIR/tmp/rootfs/root/expand_rootfs.sh
chmod +x $BINARIES_DIR/tmp/rootfs/root/expand_rootfs.sh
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
