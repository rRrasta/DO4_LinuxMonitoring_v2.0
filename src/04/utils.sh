#!/usr/bin/env bash
#
# utils.sh — вспомогательные функции
#

# Случайное число в диапазоне [min;max]
rand_range() {
  local min=$1 max=$2
  echo $(( RANDOM % (max - min + 1) + min ))
}

# Случайный выбор из массива: передаётся имя массива без $
rand_choice() {
  local arr_name=$1[@]
  local arr=( "${!arr_name}" )
  echo "${arr[$(( RANDOM % ${#arr[@]} ))]}"
}

# Генерация случайного корректного IP
random_ip() {
  echo "$(rand_range 1 254).$(rand_range 0 254).$(rand_range 0 254).$(rand_range 1 254)"
}

# Генерация и сортировка count случайных секунд в пределах суток
generate_timestamps() {
  local date=$1 count=$2
  local secs=()
  for ((i=0; i<count; i++)); do
    secs+=( "$(rand_range 0 86399)" )
  done
  IFS=$'\n' sorted=( $(printf "%s\n" "${secs[@]}" | sort -n) )
  unset IFS
  printf "%s\n" "${sorted[@]}"
}

# Форматирование timestamp в формат nginx-лога: [dd/Mon/YYYY:HH:MM:SS +zzzz]
format_timestamp() {
  local date=$1 secs=$2
  date -d "$date + $secs seconds" "+%d/%b/%Y:%H:%M:%S %z"
}
