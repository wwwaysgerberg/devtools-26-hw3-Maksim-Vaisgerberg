#!/usr/bin/env bash
set -uo pipefail
fail() { printf '%s\n' "$1" >&2; exit 2; }
[[ $# == 3 ]] || fail 'Usage: bash batch.sh INPUT_DIR REPORT_DIR LOG_DIR'
root=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd) || exit 2
[[ -x "$root/.venv/bin/python" ]] || fail 'Нет .venv: выполните подготовку проекта.'
[[ -d "$1" && -r "$1" && -x "$1" ]] || fail 'Входной каталог недоступен.'
shopt -s nullglob
files=()
for file in "$1"/*.csv; do
    [[ -f "$file" && ! -L "$file" ]] && files+=("$file")
done
[[ ${#files[@]} -gt 0 ]] || fail 'Нет обычных CSV-файлов.'
mkdir -p -- "$2" "$3" || fail 'Не удалось создать каталоги результатов.'
for directory in "$2" "$3"; do
    [[ -d "$directory" && -w "$directory" && -x "$directory" ]] || fail 'Каталог результатов недоступен для записи.'
done
processed=0 failed=0
for file in "${files[@]}"; do
    name=${file##*/}
    name=${name%.csv}
    report="$2/$name.json"
    log="$3/$name.log"
    if "$root/.venv/bin/python" "$root/app/analyzer.py" "$file" --output "$report" 2> "$log"; then
        processed=$((processed + 1))
    else
        rm -f -- "$report"
        failed=$((failed + 1))
    fi
done
printf 'processed=%d failed=%d\n' "$processed" "$failed"
[[ $failed == 0 ]]
