#!/usr/bin/env bash
set -u

if [ "$#" -ne 1 ]; then
    echo "Использование: $0 <полный_URL>" >&2
    exit 2
fi

URL="$1"

HTTP_CODE=$(curl -sS -o /dev/null -w "%{http_code}" \
    --max-time 3 \
    --no-location \
    "$URL" 2>/dev/null)

if [ "$HTTP_CODE" = "200" ]; then
    exit 0
else
    echo "Ошибка: сервис вернул HTTP $HTTP_CODE (или недоступен)." >&2
    exit 1
fi
