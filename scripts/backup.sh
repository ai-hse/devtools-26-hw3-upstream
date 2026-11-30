#!/usr/bin/env bash
set -uo pipefail

usage() {
  printf 'Использование: bash scripts/backup.sh DATA_DIR ARCHIVE.tar.gz\n' >&2
}

if (( $# != 2 )); then
  usage
  exit 2
fi

data=$1
archive=$2

if [[ ! -d "$data" ]]; then
  printf 'Нет каталога данных: %s\n' "$data" >&2
  exit 1
fi
if [[ -e "$archive" ]]; then
  printf 'Архив уже существует: %s\n' "$archive" >&2
  exit 1
fi

parent=${archive%/*}
[[ "$parent" == "$archive" ]] && parent=.
if [[ ! -d "$parent" ]]; then
  printf 'Нет каталога для архива: %s\n' "$parent" >&2
  exit 1
fi

tmp=$(mktemp "${archive}.tmp.XXXXXX") || exit 1
cleanup() {
  [[ -n "${tmp:-}" ]] && rm -f -- "$tmp"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if tar -czf "$tmp" -C "$data" .; then
  if mv -n -- "$tmp" "$archive"; then
    tmp=
    exit 0
  fi
  printf 'Не удалось переместить архив: %s\n' "$archive" >&2
  exit 1
fi

printf 'Ошибка создания архива из каталога %s\n' "$data" >&2
exit 1
