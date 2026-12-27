#!/usr/bin/env bash
set -u

if [[ $# -ne 1 || -z "$1" ]]; then
    printf 'bash scripts/probe.sh <url>\n' >&2
    exit 2
fi

url=$1

http_code=$(curl --silent --show-error \
    --connect-timeout 2 \
    --max-time 3 \
    --max-redirs 0 \
    -o /dev/null \
    -w '%{http_code}' \
    "$url")
curl_rc=$?

if [[ $curl_rc -ne 0 ]]; then
    exit 1
fi

if [[ "$http_code" == "200" ]]; then
    exit 0
fi

exit 1