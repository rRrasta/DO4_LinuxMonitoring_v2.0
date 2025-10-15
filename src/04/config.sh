#!/usr/bin/env bash
#
# Конфигурация генератора логов:
#

# Список HTTP-методов
declare -a METHODS=(GET POST PUT PATCH DELETE)

# Список ответов и их значения (HTTP status codes):
# 200 — OK: запрос выполнен успешно
# 201 — Created: ресурс создан
# 400 — Bad Request: неверный запрос (синтаксическая ошибка)
# 401 — Unauthorized: требуется аутентификация
# 403 — Forbidden: доступ запрещён
# 404 — Not Found: ресурс не найден
# 500 — Internal Server Error: внутренняя ошибка сервера
# 501 — Not Implemented: метод не реализован
# 502 — Bad Gateway: неверный ответ от вышестоящего сервера
# 503 — Service Unavailable: сервис недоступен
declare -a RESPONSE_CODES=(200 201 400 401 403 404 500 501 502 503)

# Массив с понятными названиями (для комментариев и отладки)
declare -A RESPONSE_MEANINGS=(
  [200]="OK"
  [201]="Created"
  [400]="Bad Request"
  [401]="Unauthorized"
  [403]="Forbidden"
  [404]="Not Found"
  [500]="Internal Server Error"
  [501]="Not Implemented"
  [502]="Bad Gateway"
  [503]="Service Unavailable"
)

# Список User-Agent’ов (упрощённо — категории)
declare -a AGENTS=(
  "Mozilla"
  "Google Chrome"
  "Opera"
  "Safari"
  "Internet Explorer"
  "Microsoft Edge"
  "Crawler and bot"
  "Library and net tool"
)

# Примеры URL’ов
declare -a URLS=(
  "/"
  "/index.html"
  "/home"
  "/about"
  "/contact"
  "/api/v1/users"
  "/api/v1/orders"
  "/login"
  "/logout"
  "/search?q=test"
  "/images/logo.png"
)
