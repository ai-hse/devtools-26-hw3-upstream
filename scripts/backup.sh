#!/usr/bin/env bash
set -u

if [ "$#" -ne 2 ]; then
    echo "Использование: $0 <каталог_данных> <путь_к_архиву>" >&2
    exit 2
fi

DATA_DIR="$1"
ARCHIVE="$2"

if [ ! -d "$DATA_DIR" ]; then
    echo "Ошибка: каталог данных не существует: $DATA_DIR" >&2
    exit 2
fi

if [ -e "$ARCHIVE" ]; then
    echo "Ошибка: архив уже существует: $ARCHIVE" >&2
    exit 1
fi

if ! tar -czf "$ARCHIVE" -C "$DATA_DIR" . 2>/dev/null; then
    echo "Ошибка: не удалось создать архив." >&2
    rm -f "$ARCHIVE"
    exit 1
fi

exit 0
