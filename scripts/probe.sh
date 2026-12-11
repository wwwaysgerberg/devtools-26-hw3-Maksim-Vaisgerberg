#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 1 ]]; then
    printf 'Usage: bash probe.sh URL\n' >&2
    exit 2
fi
if ! status=$(curl --disable --silent --show-error --max-time 3 --retry 0 \
    --output /dev/null --write-out '%{http_code}' "$1"); then
    printf 'Проверка не завершена: ошибка соединения или передачи.\n' >&2
    exit 1
fi
if [[ "$status" != 200 ]]; then
    printf 'Сервис не готов: HTTP %s (ожидался 200).\n' "$status" >&2
    exit 1
fi
