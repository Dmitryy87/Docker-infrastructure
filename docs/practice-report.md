# Итоговый отчёт по практике

## Цель

Спроектировать изолированную Docker-инфраструктуру из reverse proxy, backend API и базы данных с разделением сетевых зон.

## Выполненные работы

1. Описана многоконтейнерная система в `compose.yaml`.
2. Созданы сети `frontend_net`, `backend_net`, `database_net`.
3. Настроено проксирование Nginx к FastAPI по DNS-имени `backend`.
4. Реализован FastAPI с маршрутами `/health` и `/items`.
5. Создана таблица `items` и добавлена тестовая запись PostgreSQL.
6. Подключён именованный volume `postgres_data`.
7. Добавлены healthcheck, restart policy и проверка готовности зависимостей.
8. Добавлена автоматизированная приёмка `scripts/acceptance.ps1`.

## Архитектура и безопасность

Внешний пользователь имеет доступ только к Nginx на порту 8080. Backend не публикует порт на хост. PostgreSQL подключён только к `database_net`, объявленной как `internal: true`. Секреты вынесены в локальный `.env`; в репозитории хранится только `.env.example`.

## Команды запуска

```powershell
Copy-Item .env.example .env
docker compose config
docker compose up -d
.\scripts\acceptance.ps1
```

## Результат

Стенд запускается воспроизводимо, API доступен через Nginx, backend читает данные из PostgreSQL, а frontend-only контейнер не имеет общей сети с базой данных.
