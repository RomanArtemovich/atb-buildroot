#!/bin/bash

DTB_FILE="atb-rk3588-smc-r1.dtb"

SRC_DIR=${BR2_EXTERNAL_ATB_TREE_PATH}/board/rk3588/smc_r1/vendor_linux_6_1
DST_DIR=${BASE_DIR}/build/linux-custom/arch/arm64/boot/dts

# Подключаем общий файл с функцией
. "${BR2_EXTERNAL_ATB_TREE_PATH}/board/common/add_dts_to_kernel.sh"

# Вызываем общую функцию
add_dts_to_kernel
