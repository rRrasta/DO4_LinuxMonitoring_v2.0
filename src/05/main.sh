#!/usr/bin/env bash
#
# main.sh — анализ логов nginx через awk
#

set -euo pipefail

usage() {
  cat <<EOF >&2
Usage: $0 OPTION
  OPTION:
    1  — вывести все записи, отсортированные по коду ответа
    2  — вывести все уникальные IP
    3  — вывести все запросы с ошибками (4xx и 5xx)
    4  — вывести уникальные IP, упоминающиеся в ошибочных запросах
EOF
  exit 1
}

# Проверка числа параметров
if [[ $# -ne 1 ]]; then
  echo "Error: требуется ровно один параметр." >&2
  usage
fi

# Проверка, что параметр — цифра 1–4
if [[ ! $1 =~ ^[1-4]$ ]]; then
  echo "Error: параметр должен быть 1, 2, 3 или 4." >&2
  usage
fi

OPTION=$1

# Ищем файлы логов в текущей директории
LOG_FILES=(access_log_*.log)
if [[ ! -e ${LOG_FILES[0]} ]]; then
  echo "Error: файлы access_log_*.log не найдены в текущей директории." >&2
  exit 1
fi

case $OPTION in
  1)
    # Все записи, отсортированные по коду ответа ($9)
    awk '{ print $9, $0 }' "${LOG_FILES[@]}" \
      | sort -n \
      | cut -d' ' -f2-
    ;;
  2)
    # Все уникальные IP ($1)
    awk '{ print $1 }' "${LOG_FILES[@]}" \
      | sort \
      | uniq
    ;;
  3)
    # Все запросы с ошибками (коды 4xx или 5xx)
    awk '$9 ~ /^[45][0-9][0-9]$/ { print }' "${LOG_FILES[@]}"
    ;;
  4)
    # Уникальные IP среди ошибочных запросов
    awk '$9 ~ /^[45][0-9][0-9]$/ { print $1 }' "${LOG_FILES[@]}" \
      | sort \
      | uniq
    ;;
esac
