#!/usr/bin/env bash
set -euo pipefail
fail() { printf '%s\n' "$1" >&2; exit 1; }
if [[ $# != 3 ]]; then
    printf 'Usage: bash submit.sh BASE_URL CSV OUTPUT_JSON\n' >&2
    exit 2
fi
[[ -f "$2" && -r "$2" ]] || fail 'Входной CSV недоступен для чтения.'
[[ ! -d "$3" ]] || fail 'Выходной путь является каталогом.'
temporary=
trap 'if [[ -n "$temporary" ]]; then rm -f -- "$temporary"; fi' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
temporary=$(mktemp "$(dirname -- "$3")/.submit.XXXXXX") || fail 'Не удалось создать временный файл отчёта.'
# Ignore user curl settings: no implicit redirects or retries of POST.
if ! status=$(curl --disable --silent --show-error --max-time 10 --retry 0 \
    --form "file=@\"$2\"" --output "$temporary" --write-out '%{http_code}' "$1/reports"); then
    fail 'Загрузка не завершена: сетевая ошибка или ошибка записи.'
fi
[[ "$status" == 201 ]] || fail "Загрузка отклонена: HTTP $status (ожидался 201)."
# Same-directory rename publishes only a complete successful response.
mv -f -- "$temporary" "$3" || fail 'Не удалось сохранить отчёт.'
temporary=
