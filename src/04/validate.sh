#!/usr/bin/env bash
#
# validate.sh — проверка аргументов
#
function usage() {
  echo "Usage: $0 -d YYYY-MM-DD [-o OUTPUT_DIR]" >&2
  exit 1
}

# Парсим опции
while getopts ":d:o:h" opt; do
  case $opt in
    d) START_DATE=$OPTARG ;;
    o) OUTPUT_DIR=$OPTARG ;;
    h) usage ;;
    \?) echo "Error: invalid option -$OPTARG" >&2; usage ;;
    :) echo "Error: option -$OPTARG requires an argument" >&2; usage ;;
  esac
done

# Проверяем обязательный параметр
if [[ -z $START_DATE ]]; then
  echo "Error: start date (-d) is required" >&2
  usage
fi

# Проверяем формат даты
if ! date -d "$START_DATE" "+%Y-%m-%d" &>/dev/null; then
  echo "Error: invalid date format. Use YYYY-MM-DD" >&2
  exit 1
fi

# Директория вывода по умолчанию — текущая
OUTPUT_DIR=${OUTPUT_DIR:-.}

# Существует ли директория?
if [[ ! -d $OUTPUT_DIR ]]; then
  echo "Error: output directory '$OUTPUT_DIR' does not exist" >&2
  exit 1
fi
