# Изолированная Docker-инфраструктура

Учебный проект по ТЗ: Nginx принимает HTTP-запросы, проксирует их в FastAPI, а API работает с PostgreSQL. PostgreSQL доступен только через `database_net`; наружу публикуется только порт Nginx.

## Архитектура

```text
Пользователь
    |
    | TCP 8080
    v
Nginx (frontend_net + backend_net)
    |
    | HTTP backend:8000 по Docker DNS
    v
FastAPI (backend_net + database_net)
    |
    | TCP db:5432
    v
PostgreSQL (только database_net)
    |
    v
Именованный volume postgres_data
```

## Состав

- `nginx` — reverse proxy и единственная внешняя точка входа.
- `backend` — FastAPI с маршрутами `GET /health` и `GET /items`.
- `db` — PostgreSQL 16 с таблицей `items`.
- `frontend_net` — входная зона, только Nginx.
- `backend_net` — связь Nginx и FastAPI.
- `database_net` — связь FastAPI и PostgreSQL, `internal: true`.

## Запуск с нуля

```powershell
Copy-Item .env.example .env
# При необходимости измените пароль в .env
docker compose config
docker compose up -d
docker compose ps
```

Проверка API:

```powershell
Invoke-RestMethod http://localhost:8080/health
Invoke-RestMethod http://localhost:8080/items
```

Полная приёмка:

```powershell
.\scripts\acceptance.ps1
```

Остановка:

```powershell
docker compose down
```

Для удаления данных вместе с volume:

```powershell
docker compose down -v
```

## Проверки сети и устойчивости

```powershell
docker network inspect praktika_frontend_net
docker network inspect praktika_backend_net
docker network inspect praktika_database_net
docker compose exec nginx getent hosts backend
docker compose exec backend python -c "import socket; print(socket.gethostbyname('db'))"
docker compose logs --tail=100 nginx backend db
```

Детальные результаты находятся в `docs/test-report.md`, матрица разрешённых связей — в `docs/network-matrix.md`, итоговый отчёт — в `docs/practice-report.md`.

## Безопасность

Реальные секреты хранятся только в локальном `.env`, который исключён из Git. `.env.example` содержит безопасные демонстрационные значения. PostgreSQL и FastAPI не публикуют порты на хост, контейнеры не используют `privileged` и Docker socket.
## Диаграмма архитектуры

```mermaid
flowchart LR
    U[Пользователь] -->|localhost:8080| N[Nginx]
    N -->|backend:8000| API[FastAPI]
    API -->|db:5432| DB[(PostgreSQL)]
    DB --> VOL[(postgres_data)]
```

Полная схема сетей и разрешённых связей находится в `docs/architecture.md` и `docs/network-matrix.md`.
