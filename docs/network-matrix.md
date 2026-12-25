# Матрица сетевой сегментации

## Диаграмма разрешённых связей

```mermaid
flowchart LR
    Host[Хост] -->|TCP 8080 -> 80| N[Nginx]
    N -->|HTTP 8000| API[Backend API]
    API -->|TCP 5432| DB[(PostgreSQL)]

    Front[Frontend-only<br/>container] -.->|TCP 5432: DENIED| DB
    N -.->|TCP 5432: DENIED| DB

    classDef allowed fill:#d1fae5,stroke:#047857,color:#064e3b;
    classDef denied fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d;
    class Host,N,API,DB allowed;
    class Front denied;
```

| Источник | Назначение | Протокол | Результат |
|---|---|---|---|
| Хост | Nginx | TCP 8080 -> 80 | Разрешено |
| Nginx | Backend API | HTTP 8000 | Разрешено |
| Backend API | PostgreSQL | TCP 5432 | Разрешено |
| Nginx | PostgreSQL | TCP 5432 | Запрещено: нет общей сети |
| Frontend-only контейнер | PostgreSQL | TCP 5432 | Запрещено: нет общей сети |
| PostgreSQL | Nginx / Backend | Инициирование | Не требуется |
