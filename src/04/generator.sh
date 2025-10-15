#!/usr/bin/env bash
#
# generator.sh — функции генерации одного лог-файла
#

# generate_log_file <YYYY-MM-DD> <output_file>
generate_log_file() {
  local date=$1
  local output_file=$2

  # число записей от 100 до 1000
  local count=$(rand_range 100 1000)

  # подготовим файл
  : > "$output_file"

  # сгенерируем упорядоченные по времени метки
  mapfile -t timestamps < <( generate_timestamps "$date" "$count" )

  for secs in "${timestamps[@]}"; do
    local ip=$(random_ip)
    local method=$(rand_choice METHODS)
    local url=$(rand_choice URLS)
    local status=$(rand_choice RESPONSE_CODES)
    local bytes=$(rand_range 200 5000)
    # referer — с вероятностью 1/5 “-”, иначе случайный URL
    local referer=$([ $((RANDOM%5)) -eq 0 ] && echo "-" || rand_choice URLS)
    local ua=$(rand_choice AGENTS)
    local ts=$(format_timestamp "$date" "$secs")

    # combined формат:
    # $remote_addr - - [$time_local] "$request" $status $body_bytes_sent "$http_referer" "$http_user_agent"
    echo "$ip - - [$ts] \"$method $url HTTP/1.1\" $status $bytes \"$referer\" \"$ua\"" \
      >> "$output_file"
  done
}
