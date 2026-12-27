#!/usr/bin/env bash
set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project_root=$(CDPATH= cd -- "$script_dir/.." && pwd)

venv_python="$project_root/.venv/bin/python"

if [[ ! -x "$venv_python" ]]; then
    printf 'Нет венва или проблема с окружением какая-то: %s\n' "$venv_python" >&2
    exit 1
fi

host="${HOST:-127.0.0.1}"
port="${PORT:-8080}"
data_dir="${DATA_DIR:-$project_root/work/data}"

if ! mkdir -p -- "$data_dir/reports" 2>/dev/null; then
    printf 'Низзя создать каталог данных: %s\n' "$data_dir" >&2
    exit 1
fi

probe_file="$data_dir/.write_test.$$"
if ! : > "$probe_file" 2>/dev/null; then
    printf 'You shall not pass to каталог данных: %s\n' "$data_dir" >&2
    exit 1
fi
rm -f -- "$probe_file"


export HOST="$host"
export PORT="$port"
export DATA_DIR="$data_dir"

cd -- "$project_root"

exec "$venv_python" "$project_root/app/server.py"
