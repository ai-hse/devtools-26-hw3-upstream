#!/usr/bin/env bash
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project_root=$(CDPATH= cd -- "$script_dir/.." && pwd)

if [[ $# -ne 3 ]]; then
    printf 'bash scripts/batch.sh <input_dir> <reports_dir> <logs_dir>\n' >&2
    exit 2
fi

input_dir=$1
reports_dir=$2
logs_dir=$3

if [[ ! -d "$input_dir" ]]; then
    printf 'Входной каталог не существует: %s\n' "$input_dir" >&2
    exit 2
fi

if ! mkdir -p -- "$reports_dir" "$logs_dir" 2>/dev/null; then
    printf 'Не удалось создать каталоги результатов.\n' >&2
    exit 2
fi

if [[ ! -w "$reports_dir" || ! -w "$logs_dir" ]]; then
    printf 'Нет прав на запись в каталоги результатов.\n' >&2
    exit 2
fi

venv_python="$project_root/.venv/bin/python"
if [[ -x "$venv_python" ]]; then
    python_bin="$venv_python"
else
    python_bin="python3"
fi

analyzer="$project_root/app/analyzer.py"
if [[ ! -f "$analyzer" ]]; then
    printf 'Не найден анализатор: %s\n' "$analyzer" >&2
    exit 2
fi


shopt -s nullglob
csv_files=()
for entry in "$input_dir"/*.csv; do
    if [[ ! -L "$entry" && -f "$entry" ]]; then
        csv_files+=("$entry")
    fi
done
shopt -u nullglob

if [[ ${#csv_files[@]} -eq 0 ]]; then
    printf 'В каталоге нет подходящих файлов *.csv: %s\n' "$input_dir" >&2
    exit 2
fi

processed=0
failed=0

for csv_path in "${csv_files[@]}"; do
    base_name=$(basename -- "$csv_path")
    stem=${base_name%.csv}

    report_path="$reports_dir/$stem.json"
    log_path="$logs_dir/$stem.log"
    tmp_report="$reports_dir/.${stem}.json.tmp.$$"

    set -o pipefail
    "$python_bin" "$analyzer" "$csv_path" --output "$tmp_report" 2> >(tee -- "$log_path" >&2)
    rc=$?
    set +o pipefail

    if [[ $rc -eq 0 ]]; then
        mv -f -- "$tmp_report" "$report_path"
        processed=$((processed + 1))
    else
        rm -f -- "$tmp_report" "$report_path"
        failed=$((failed + 1))
    fi
done

printf 'processed=%d failed=%d\n' "$processed" "$failed"

if [[ $failed -gt 0 ]]; then
    exit 1
fi
exit 0