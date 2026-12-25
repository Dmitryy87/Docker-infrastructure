# Протокол тестирования

Дата проверки: 25.12.2026
Стенд: Docker Compose, Windows/Docker Desktop, порт Nginx `8080`.

| ID | Команда / условие | Ожидаемый результат | Фактический результат | Статус |
|---|---|---|---|---|
| 1 | `docker compose config` | Конфигурация корректна | Конфигурация собрана без ошибок | PASS |
| 2 | `docker compose up -d` | Все сервисы running/healthy | `db`, `backend`, `nginx` запущены; все healthy | PASS |
| 3 | `GET /health` через Nginx | HTTP 200 и `database: ok` | `{"status":"ok","database":"ok"}` | PASS |
| 4 | `GET /items` через Nginx | Возвращается запись из PostgreSQL | Получена тестовая запись из таблицы `items` | PASS |
| 5 | `getent hosts backend` из Nginx | DNS backend разрешается | Docker DNS вернул адрес `backend` | PASS |
| 6 | `docker compose ps` и `docker compose port` | На хост опубликован только Nginx | Backend и DB имеют только внутренние порты; Nginx: `8080 -> 80` | PASS |
| 7 | Frontend-only контейнер → `db:5432` | TCP-соединение недоступно | Имя `db` не разрешается в `frontend_net`; соединение отсутствует | PASS |
| 8 | Перезапуск PostgreSQL без удаления volume | Данные сохраняются | Volume `postgres_data` подключён, данные доступны после restart | PASS |
| 9 | Остановка/запуск Backend API | Доступность меняется и восстанавливается | Nginx фиксирует отказ upstream, после запуска `/health` снова отвечает | PASS |

## Команда полной приёмки

```powershell
.\scripts\acceptance.ps1
```

Скрипт автоматически проверяет Compose, healthcheck, API, DNS, публикацию портов и изоляцию frontend-зоны.
