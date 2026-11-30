#!/usr/bin/env bash
set -uo pipefail

usage() {
  printf 'Использование: bash scripts/batch.sh INPUT_CSV_DIR REPORT_DIR LOG_DIR\n' >&2
}

if (( $# != 3 )); then
  usage
  exit 2
fi

input=$1
reports=$2
logs=$3

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
python="$root/.venv/bin/python"
analyzer="$root/app/analyzer.py"

if [[ ! -d "$input" ]]; then
  printf 'Нет входного каталога: %s\n' "$input" >&2
  exit 2
fi
if ! mkdir -p -- "$reports" "$logs"; then
  printf 'Не удалось подготовить каталоги результатов\n' >&2
  exit 2
fi
if [[ ! -x "$python" ]]; then
  printf 'Не найдено виртуальное окружение: %s\n' "$python" >&2
  exit 2
fi

shopt -s nullglob
files=()
for csv in "$input"/*.csv; do
  [[ -f "$csv" && ! -L "$csv" ]] && files+=("$csv")
done

if (( ${#files[@]} == 0 )); then
  printf 'В каталоге нет обычных CSV-файлов: %s\n' "$input" >&2
  exit 2
fi

processed=0
failed=0

for csv in "${files[@]}"; do
  name=${csv##*/}
  name=${name%.csv}
  report="$reports/$name.json"
  log="$logs/$name.log"
  tmp="$reports/.$name.$$.tmp.json"

  rm -f -- "$tmp"
  if "$python" "$analyzer" "$csv" --output "$tmp" 2> "$log"; then
    if mv -f -- "$tmp" "$report"; then
      ((processed+=1))
    else
      printf 'Не удалось записать отчёт: %s\n' "$report" >&2
      rm -f -- "$tmp" "$report"
      ((failed+=1))
    fi
  else
    # Анализатор не трогает старый отчёт при ошибке CSV — удаляем его сами.
    rm -f -- "$tmp" "$report"
    ((failed+=1))
  fi
done

printf 'processed=%d failed=%d\n' "$processed" "$failed"
(( failed == 0 ))

