#!/usr/bin/env bash
set -u

if [ "$#" -ne 3 ]; then
    echo "Использование: $0 <входная_папка> <папка_отчётов> <папка_логов>" >&2
    exit 2
fi

IN_DIR="$1"
OUT_DIR="$2"
LOG_DIR="$3"

if [ ! -d "$IN_DIR" ]; then
    echo "Ошибка: входной каталог не существует: $IN_DIR" >&2
    exit 2
fi

mkdir -p "$OUT_DIR" "$LOG_DIR" || {
    echo "Ошибка: не удалось создать каталоги результатов." >&2
    exit 2
}

processed=0
failed=0
found_csv=0

ANALYZER="./app/analyzer.py"
PYTHON="./.venv/Scripts/python.exe"
if [ ! -f "$PYTHON" ]; then
    PYTHON="./.venv/bin/python"
fi

while IFS= read -r file; do
    found_csv=1
    filename=$(basename "$file")
    basename_no_ext="${filename%.csv}"
    
    out_file="$OUT_DIR/$basename_no_ext.json"
    log_file="$LOG_DIR/$basename_no_ext.log"

    if $PYTHON "$ANALYZER" --output "$out_file" "$file" > /dev/null 2> "$log_file"; then
        processed=$((processed + 1))
    else
        failed=$((failed + 1))
        rm -f "$out_file"
    fi
done < <(find "$IN_DIR" -maxdepth 1 -type f -name "*.csv" ! -name ".*")

if [ "$found_csv" -eq 0 ]; then
    echo "Ошибка: во входном каталоге не найдено CSV-файлов." >&2
    exit 2
fi

echo "processed=$processed failed=$failed"

if [ "$failed" -gt 0 ]; then
    exit 1
else
    exit 0
fi
