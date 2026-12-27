#!/usr/bin/env bash
set -u

if [[ $# -ne 3 ]]; then
    printf 'bash scripts/submit.sh <base_url> <csv_path> <out_path>\n' >&2
    exit 2
fi

base_url=$1
csv_path=$2
out_path=$3

if [[ ! -f "$csv_path" || ! -r "$csv_path" ]]; then
    printf 'нет входного файла или он недоступен: %s\n' "$csv_path" >&2
    exit 1
fi

out_dir=$(dirname -- "$out_path")
if [[ ! -d "$out_dir" || ! -w "$out_dir" ]]; then
    printf 'Каталог выходного файла недоступен: %s\n' "$out_dir" >&2
    exit 1
fi

tmp_body=$(mktemp -- "$out_dir/.submit.XXXXXX")
tmp_code=$(mktemp -- "$out_dir/.submit_code.XXXXXX")
curl_pid=""
interrupted=0

cleanup() {
    rm -f -- "$tmp_body" "$tmp_code"
}

on_signal() {
    interrupted=1
    if [[ -n "$curl_pid" ]] && kill -0 "$curl_pid" 2>/dev/null; then
        kill -TERM "$curl_pid" 2>/dev/null || true
        wait "$curl_pid" 2>/dev/null || true
    fi
    cleanup
    exit 130
}

trap cleanup EXIT
trap on_signal INT TERM

curl --silent --show-error \
    --connect-timeout 5 \
    --max-time 10 \
    --max-redirs 0 \
    -o "$tmp_body" \
    -w '%{http_code}' \
    -F "file=@${csv_path}" \
    "${base_url}/reports" > "$tmp_code" &
curl_pid=$!

wait "$curl_pid"
curl_rc=$?
curl_pid=""

if [[ $interrupted -ne 0 ]]; then
    exit 130
fi

if [[ $curl_rc -ne 0 ]]; then
    printf 'Ошибка HTTP (curl код %d).\n' "$curl_rc" >&2
    exit 1
fi

http_code=$(cat -- "$tmp_code" 2>/dev/null || printf '000')

if [[ "$http_code" != "201" ]]; then
    printf 'Сервер вернул неуспешный статус %s.\n' "$http_code" >&2
    exit 1
fi

if [[ ! -s "$tmp_body" ]]; then
    printf 'Пустое тело ответа при статусе 201.\n' >&2
    exit 1
fi

if ! mv -f -- "$tmp_body" "$out_path"; then
    printf 'Не удалось записать выходной файл: %s\n' "$out_path" >&2
    exit 1
fi

exit 0