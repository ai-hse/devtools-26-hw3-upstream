#!/usr/bin/env bash
set -e

cd "$(dirname "$0")/.." || exit 1

if [ -f ".venv/bin/python" ]; then
    PYTHON=".venv/bin/python"
elif [ -f ".venv/Scripts/python.exe" ]; then
    PYTHON=".venv/Scripts/python.exe"
else
    echo "Ошибка: виртуальное окружение .venv не найдено." >&2
    exit 1
fi

export HOST="${HOST:-127.0.0.1}"
export PORT="${PORT:-8080}"
export DATA_DIR="${DATA_DIR:-work/data}"

if [[ "$DATA_DIR" != /* ]]; then
    export DATA_DIR="$(pwd)/$DATA_DIR"
fi

if ! mkdir -p "$DATA_DIR" 2>/dev/null || ! touch "$DATA_DIR/.write_test" 2>/dev/null; then
    echo "Ошибка: нет прав на запись в каталог данных: $DATA_DIR" >&2
    exit 1
fi
rm -f "$DATA_DIR/.write_test"

echo "Запуск сервера на $HOST:$PORT, данные в $DATA_DIR..."
exec $PYTHON app/server.py
