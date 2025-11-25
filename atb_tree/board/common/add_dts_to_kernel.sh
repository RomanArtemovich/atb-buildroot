# board/common/add_dts_to_kernel.sh

add_dts_to_kernel() {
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

    # Создаем символьные ссылки только на файлы dts, dtsi и dtso
    for file in $(find ${SRC_DIR} -type f -name "*.dts*"); do
        filename=$(echo ${file} | sed "s|${SRC_DIR}/||")
        ln -f -s "${file}" "${DST_DIR}/${filename}"
    done

    if ! grep -q "dtb-y += ${DTB_FILE}" "${DST_DIR}/Makefile"; then
        echo "dtb-y += ${DTB_FILE}.dtb" >> "${DST_DIR}/Makefile"
        echo "DTC_FLAGS_${DTB_FILE} := -@" >> "${DST_DIR}/Makefile" # для работы overlay
    fi

    # Добавляем оверлеи
    for dtbo in ${DTBO_FILE}; do
        if ! grep -q "dtbo-y += ${dtbo}" "${DST_DIR}/Makefile"; then
            echo "dtbo-y += ${dtbo}.dtbo" >> "${DST_DIR}/Makefile"
        fi
    done
}
