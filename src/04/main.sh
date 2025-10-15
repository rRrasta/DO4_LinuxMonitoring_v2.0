#!/usr/bin/env bash
#
# main.sh — основной сценарий
#

# находим свою директорию
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# подключаем модули
source "$SCRIPT_DIR/validate.sh"
source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/utils.sh"
source "$SCRIPT_DIR/generator.sh"

# Генерируем 5 файлов, начиная с START_DATE
for offset in {0..4}; do
  # вычисляем дату для текущего файла
  current_date=$( date -d "$START_DATE + $offset days" "+%Y-%m-%d" )
  out_file="$OUTPUT_DIR/access_log_$current_date.log"
  echo "Generating $out_file (date $current_date)…"
  generate_log_file "$current_date" "$out_file"
done

echo "Done."
