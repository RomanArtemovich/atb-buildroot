#!/bin/bash

DTB_FILE="atb-rk3568-mpc-r2"
DTBO_FILE="overlay-atb-rk3568-mpc-r2-msata \
           overlay-atb-rk3568-mpc-r2-wifi-bt \
           overlay-atb-rk3568-mpc-r2-gnss-9600 \
           overlay-atb-rk3568-mpc-r2-gnss-115200"

SRC_DIR=${BR2_EXTERNAL_ATB_TREE_PATH}/board/rk3568/mpc_r2/mainline_linux_6_16
DST_DIR=${BASE_DIR}/build/linux-custom/arch/arm64/boot/dts

# Подключаем общий файл с функцией
. "${BR2_EXTERNAL_ATB_TREE_PATH}/board/common/add_dts_to_kernel.sh"

# Вызываем общую функцию
add_dts_to_kernel
