# /home/edvard828/DevOps/DO4_LinuxMonitoring_v2.0.ID_356280-1/src/09/main.sh
#!/usr/bin/env bash
set -euo pipefail

OUT="/var/www/html/metrics/index.html"
OWNER="www-data:www-data"

mkdir -p "$(dirname "$OUT")"

# Безопасная очистка временного файла при выходе
tmpfile=""
cleanup() { [[ -n "${tmpfile:-}" && -f "$tmpfile" ]] && rm -f "$tmpfile" || true; }
trap cleanup EXIT

cpu_usage_pct() {
  # считаем загрузку CPU по разнице /proc/stat за 1 секунду
  read -r _ u1 n1 s1 i1 io1 irq1 sirq1 rest < /proc/stat
  sleep 1
  read -r _ u2 n2 s2 i2 io2 irq2 sirq2 rest2 < /proc/stat
  local idle=$((i2 - i1))
  local total=$(( (u2-u1) + (n2-n1) + (s2-s1) + (i2-i1) + (io2-io1) + (irq2-irq1) + (sirq2-sirq1) ))
  local used=$((total - idle))
  awk -v u="$used" -v t="$total" 'BEGIN{ if(t<=0){print "0.00"} else {printf "%.2f", (u/t)*100} }'
}

mem_free_bytes() {
  awk '/MemAvailable:/ {print $2*1024}' /proc/meminfo
}

disk_free_bytes() {
  df -B1 -P / | awk 'NR==2{print $4}'
}

while :; do
  CPU="$(cpu_usage_pct)"
  MEM_FREE="$(mem_free_bytes)"
  DISK_FREE="$(disk_free_bytes)"

  tmpfile="$(mktemp)"
  {
    echo "# HELP cpu_used_in_percent The total CPU used as percent value"
    echo "# TYPE cpu_used_in_percent gauge"
    echo "cpu_used_in_percent $CPU"

    echo "# HELP free_mem_in_bytes The free RAM left in bytes"
    echo "# TYPE free_mem_in_bytes gauge"
    echo "free_mem_in_bytes $MEM_FREE"

    echo "# HELP free_hd_space_in_bytes The total number of bytes free on root fs"
    echo "# TYPE free_hd_space_in_bytes gauge"
    echo "free_hd_space_in_bytes $DISK_FREE"
  } > "$tmpfile"

  # Атомарная замена + корректные права для nginx
  install -m 644 "$tmpfile" "$OUT"
  chown "$OWNER" "$OUT"

  # частота обновления: 1s уже ушла на CPU, добавим паузу 2s
  sleep 2
done
