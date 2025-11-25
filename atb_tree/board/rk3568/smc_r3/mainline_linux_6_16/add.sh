#!/bin/bash

DTB_FILE="atb-rk3568-smc-r3"
DTBO_FILE="overlay-atb-rk3568-smc-r3-sata \
           overlay-atb-rk3568-smc-r3-wifi-bt"

SRC_DIR=${BR2_EXTERNAL_ATB_TREE_PATH}/board/rk3568/smc_r3/mainline_linux_6_16
DST_DIR=${BASE_DIR}/build/linux-custom/arch/arm64/boot/dts

# Подключаем общий файл с функцией
. "${BR2_EXTERNAL_ATB_TREE_PATH}/board/common/add_dts_to_kernel.sh"

# Вызываем общую функцию
add_dts_to_kernel
