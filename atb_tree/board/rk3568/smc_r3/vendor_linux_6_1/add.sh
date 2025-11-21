#!/bin/bash

DTB_FILE="atb-rk3568-smc-r3.dtb"
DTBO_FILE="overlay-atb-rk3568-smc-r3-sata.dtbo \
           overlay-atb-rk3568-smc-r3-wifi-bt.dtbo"

SRC_DIR=${BR2_EXTERNAL_ATB_TREE_PATH}/board/rk3568/smc_r3/vendor_linux_6_1
DST_DIR=${BASE_DIR}/build/linux-custom/arch/arm64/boot/dts

# Проверяем существование директорий
if [ ! -d "${SRC_DIR}" ]; then
    echo "Ошибка: Директория ${SRC_DIR} не существует"
    exit 1
fi

if [ ! -d "${DST_DIR}" ]; then
    echo "Ошибка: Директория ${DST_DIR} не существует"
    exit 1
fi

# Проверяем и добавляем строку в Makefile если необходимо
if [ ! -f "${DST_DIR}/Makefile" ]; then
    echo "Предупреждение: Файл ${DST_DIR}/Makefile не найден"
fi

if ! grep -q "subdir-y += atb" "${DST_DIR}/Makefile"; then
    echo "subdir-y += atb" >> "${DST_DIR}/Makefile"
fi

DST_DIR=${DST_DIR}/atb
mkdir -p ${DST_DIR}
touch ${DST_DIR}/Makefile

# Создаем символьные ссылки только на файлы dts и dtsi
for file in $(find ${SRC_DIR} -type f -name "*.dts" -o -name "*.dtsi"); do
    filename=$(echo ${file} | sed "s|${SRC_DIR}/||")
    ln -f -s "${file}" "${DST_DIR}/${filename}"
done

if ! grep -q "dtb-y += ${DTB_FILE}" "${DST_DIR}/Makefile"; then
    echo "dtb-y += ${DTB_FILE}" >> "${DST_DIR}/Makefile"
fi

for dtbo in ${DTBO_FILE}; do
    if ! grep -q "dtbo-y += ${dtbo}" "${DST_DIR}/Makefile"; then
        echo "dtbo-y += ${dtbo}" >> "${DST_DIR}/Makefile"
    fi
done
