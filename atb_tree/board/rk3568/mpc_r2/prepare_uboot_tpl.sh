#!/bin/bash

set -e

################################################################################
# Prepare Rockchip TPL for U-Boot
################################################################################

RKBIN_DIR=\
${BR2_EXTERNAL_ATB_TREE_PATH}/board/common/rkbin/rk356x-linux5.10_release_v1.4.0a

TPL=${RKBIN_DIR}/rk3568_ddr_1560MHz_v1.19.bin
BL31=${RKBIN_DIR}/rk3568_bl31_v1.44.elf
DDRBIN_TOOL=${RKBIN_DIR}/ddrbin_tool

mkdir -p ${BINARIES_DIR}
rm -f ${BINARIES_DIR}/tpl.bin ${BINARIES_DIR}/bl31.elf ${BINARIES_DIR}/tpl.conf
cp ${TPL} ${BINARIES_DIR}/tpl.bin
cp ${BL31} ${BINARIES_DIR}/bl31.elf

# Read TPL configuration
${DDRBIN_TOOL} rk3568 -g ${BINARIES_DIR}/tpl.conf ${BINARIES_DIR}/tpl.bin

# Change TPL configuration
sed -i 's/uart baudrate=1500000/uart baudrate=115200/g' ${BINARIES_DIR}/tpl.conf

# Write TPL configuration
${DDRBIN_TOOL} rk3568 ${BINARIES_DIR}/tpl.conf ${BINARIES_DIR}/tpl.bin > /dev/null

################################################################################
