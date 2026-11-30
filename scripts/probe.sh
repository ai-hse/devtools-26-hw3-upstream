#!/usr/bin/env bash
set -uo pipefail

if (( $# != 1 )); then
  printf 'Использование: bash scripts/probe.sh FULL_URL\n' >&2
  exit 2
fi

url=$1
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 3 --no-location -- "$url") || exit 1
[[ "$code" == 200 ]] || exit 1
exit 0
