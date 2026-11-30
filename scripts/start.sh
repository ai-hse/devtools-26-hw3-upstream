#!/usr/bin/env bash
set -uo pipefail

if (( $# != 0 )); then
  printf 'Использование: bash scripts/start.sh (без аргументов)\n' >&2
  exit 2
fi

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
python="$root/.venv/bin/python"

if [[ ! -x "$python" ]]; then
  printf 'Не найдено виртуальное окружение: %s\n' "$python" >&2
  printf 'Создайте его: python3 -m venv .venv && .venv/bin/python -m pip install -r requirements.txt\n' >&2
  exit 1
fi

exec "$python" "$root/app/server.py"
