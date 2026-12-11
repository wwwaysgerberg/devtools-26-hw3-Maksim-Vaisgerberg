#!/usr/bin/env bash
set -euo pipefail
fail() { printf '%s\n' "$1" >&2; exit 1; }
if [[ $# != 2 ]]; then
    printf 'Usage: bash backup.sh DATA_DIR ARCHIVE\n' >&2
    exit 2
fi
[[ -d "$1" && -r "$1" && -x "$1" ]] || fail 'Каталог данных недоступен.'
[[ ! -e "$2" && ! -L "$2" ]] || fail 'Архив уже существует; он оставлен без изменений.'
temporary=
trap 'if [[ -n "$temporary" ]]; then rm -f -- "$temporary"; fi' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
temporary=$(mktemp "$(dirname -- "$2")/.backup.XXXXXX") || fail 'Не удалось создать временный архив.'
# Archive the contents, including hidden files, relative to the data root.
tar -czf "$temporary" -C "$1" . || fail 'Не удалось прочитать данные или записать архив.'
# Publish without overwriting an existing archive.
ln -- "$temporary" "$2" || fail 'Не удалось сохранить архив; существующий файл не изменён.'
