#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  printf 'Использование: %s <src_dir> <dst_archive.tar.gz>\n' "$0" >&2
  exit 1
fi

src_dir="$1"
dst_archive="$2"

if [ ! -d "$src_dir" ]; then
  printf 'Ошибка: исходный каталог не найден: %s\n' "$src_dir" >&2
  exit 1
fi

if [ -e "$dst_archive" ]; then
  printf 'Ошибка: архив уже существует: %s\n' "$dst_archive" >&2
  exit 1
fi

dst_dir="$(dirname "$dst_archive")"
mkdir -p "$dst_dir"

tmp_archive="$(mktemp "${dst_dir}/.backup.XXXXXX.tar.gz")"
cleanup() {
  rm -f "$tmp_archive"
}
trap cleanup EXIT

tar -czf "$tmp_archive" -C "$src_dir" .
mv -n "$tmp_archive" "$dst_archive"
trap - EXIT
