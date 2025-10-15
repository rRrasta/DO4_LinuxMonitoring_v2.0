#!/usr/bin/env bash
#
# main.sh — запуск GoAccess для анализа ngx-логов в real-time HTML
#
set -euo pipefail

usage() {
  cat <<EOF >&2
Usage: $0 -d LOG_DIR [-p PORT]
  -d LOG_DIR   директория, где лежат access_log_*.log (обязательно)
  -p PORT      порт для веб-интерфейса GoAccess (по умолчанию 7890)
EOF
  exit 1
}

# --- парсим и валидируем опции ---
PORT=7890
LOG_DIR=

while getopts ":d:p:h" opt; do
  case $opt in
    d) LOG_DIR=$OPTARG ;;
    p)
      if ! [[ $OPTARG =~ ^[0-9]+$ ]] || (( OPTARG<1 || OPTARG>65535 )); then
        echo "Error: порт должен быть числом от 1 до 65535." >&2
        usage
      fi
      PORT=$OPTARG
      ;;
    h) usage ;;
    \?) echo "Error: недопустимый ключ -$OPTARG" >&2; usage ;;
    :)  echo "Error: опция -$OPTARG требует аргумент" >&2; usage ;;
  esac
done

if [[ -z $LOG_DIR ]]; then
  echo "Error: требуется указать директорию с логами через -d." >&2
  usage
fi

if [[ ! -d $LOG_DIR ]]; then
  echo "Error: каталог '$LOG_DIR' не существует." >&2
  exit 1
fi

shopt -s nullglob
LOG_FILES=( "$LOG_DIR"/access_log_*.log )
if [[ ${#LOG_FILES[@]} -eq 0 ]]; then
  echo "Error: в '$LOG_DIR' нет файлов access_log_*.log." >&2
  exit 1
fi
shopt -u nullglob

# --- проверяем, что goaccess установлен ---
if ! command -v goaccess &>/dev/null; then
  echo "GoAccess не найден. Устанавливаю..."
  sudo apt-get update
  sudo apt-get install -y goaccess
fi

# --- запускаем GoAccess в режиме real-time HTML ---
echo "Запускаю GoAccess…"
echo "  Логи: ${LOG_FILES[*]}"
echo "  Порт: $PORT"
echo
echo "Теперь откройте в браузере http://localhost:$PORT/"

exec goaccess \
  "${LOG_FILES[@]}" \
  --log-format=COMBINED \
  --real-time-html \
  --addr=0.0.0.0 \
  --port="$PORT"
