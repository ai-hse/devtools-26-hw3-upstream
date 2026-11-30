#!/usr/bin/env bash
set -uo pipefail

usage() {
  printf 'Использование: bash scripts/submit.sh BASE_URL CSV OUT_JSON\n' >&2
}

if (( $# != 3 )); then
  usage
  exit 2
fi

base=$1
csv=$2
out=$3

if [[ ! -f "$csv" ]]; then
  printf 'Нет входного CSV: %s\n' "$csv" >&2
  exit 1
fi

dir=${out%/*}
[[ "$dir" == "$out" ]] && dir=.
if [[ ! -d "$dir" ]]; then
  printf 'Нет каталога для результата: %s\n' "$dir" >&2
  exit 1
fi

body=$(mktemp "$dir/.submit-body.XXXXXX") || exit 1
headers=$(mktemp "$dir/.submit-headers.XXXXXX") || {
  rm -f -- "$body"
  exit 1
}

curl_pid=
cleanup() {
  if [[ -n "$curl_pid" ]]; then
    kill "$curl_pid" 2>/dev/null || true
  fi
  rm -f -- "$body" "$headers"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

curl -sS --no-location --max-time 10 \
  -D "$headers" -o "$body" \
  -F "file=@$csv" -- "$base/reports" &
curl_pid=$!

if ! wait "$curl_pid"; then
  printf 'Ошибка запроса или передача оборвана: %s\n' "$base" >&2
  exit 1
fi
curl_pid=

status=$(awk 'NR == 1 { print $2 }' "$headers")
if [[ "$status" != 201 ]]; then
  printf 'Неожиданный HTTP-статус: %s\n' "${status:-нет ответа}" >&2
  exit 1
fi
if [[ ! -s "$body" ]]; then
  printf 'Пустое тело ответа\n' >&2
  exit 1
fi

chmod 644 "$body" || exit 1
mv -f -- "$body" "$out" || exit 1
exit 0
