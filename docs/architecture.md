# Архитектурная схема

## Поток запросов

```mermaid
flowchart LR
    U[Пользователь / curl] -->|HTTP :8080| N[Nginx<br/>reverse proxy]
    N -->|HTTP :8000<br/>DNS: backend| B[FastAPI Backend]
    B -->|TCP :5432<br/>DNS: db| D[(PostgreSQL)]
    D --> V[(postgres_data<br/>Docker Volume)]

    subgraph FRONTEND[frontend_net]
        N
    end
    subgraph BACKEND[backend_net]
        N
        B
    end
    subgraph DATABASE[database_net internal: true]
        B
        D
    end
```

## Сетевое подключение контейнеров

```mermaid
graph TB
    subgraph Host[Хост]
        Port[Только опубликованный порт 8080]
    end
    subgraph Docker[Docker Engine]
        subgraph F[frontend_net / bridge]
            N[Nginx]
        end
        subgraph BNet[backend_net / bridge]
            N2[Nginx]
            API[Backend API]
        end
        subgraph DNet[database_net / bridge / internal]
            API2[Backend API]
            DB[(PostgreSQL)]
        end
    end
    Port --> N
    N2 --- API
    API2 --- DB
```

`database_net` объявлена как `internal: true`. PostgreSQL не подключён к `frontend_net` и `backend_net`, поэтому прямой доступ из Nginx и frontend-only контейнера отсутствует.
