#!/usr/bin/env bash
set -u

if [ "$#" -ne 3 ]; then
    echo "Использование: $0 <базовый_URL> <путь_к_CSV> <путь_к_выходному_JSON>" >&2
    exit 2
fi

BASE_URL="$1"
INPUT_FILE="$2"
OUTPUT_FILE="$3"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Ошибка: входной файл не найден: $INPUT_FILE" >&2
    exit 1
fi

TMP_OUTPUT=$(mktemp)
TMP_HEADERS=$(mktemp)
trap 'rm -f "$TMP_OUTPUT" "$TMP_HEADERS"' EXIT SIGINT SIGTERM

HTTP_CODE=$(curl -sS -X POST \
    -F "file=@$INPUT_FILE" \
    -D "$TMP_HEADERS" \
    -o "$TMP_OUTPUT" \
    --max-time 10 \
    --fail-with-body \
    -w "%{http_code}" \
    "$BASE_URL/reports" 2>/dev/null)

if [ "$HTTP_CODE" = "000" ]; then
    echo "Ошибка: сетевая ошибка или таймаут при подключении к серверу." >&2
    exit 1
fi

if [ "$HTTP_CODE" -ne 201 ]; then
    echo "Ошибка: сервер вернул статус $HTTP_CODE." >&2
    exit 1
fi

CONTENT_LENGTH=$(grep -i "^Content-Length:" "$TMP_HEADERS" | tr -d '\r' | awk '{print $2}')
if [ -n "$CONTENT_LENGTH" ]; then
    ACTUAL_SIZE=$(wc -c < "$TMP_OUTPUT")
    if [ "$ACTUAL_SIZE" -ne "$CONTENT_LENGTH" ]; then
        echo "Ошибка: ответ сервера оборван (ожидалось $CONTENT_LENGTH байт, получено $ACTUAL_SIZE)." >&2
        exit 1
    fi
fi

if ! mv "$TMP_OUTPUT" "$OUTPUT_FILE"; then
    echo "Ошибка: не удалось записать выходной файл." >&2
    exit 1
fi

exit 0
