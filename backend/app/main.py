import logging
import os
from contextlib import asynccontextmanager


import psycopg
from fastapi import FastAPI, HTTPException

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("backend")
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://praktika:praktika_dev_password@db:5432/praktika")


def init_db() -> None:
    with psycopg.connect(DATABASE_URL, connect_timeout=5) as conn:
        conn.execute("CREATE TABLE IF NOT EXISTS items (id SERIAL PRIMARY KEY, name TEXT NOT NULL, created_at TIMESTAMPTZ DEFAULT now())")
        conn.execute("INSERT INTO items (name) SELECT 'Первый элемент' WHERE NOT EXISTS (SELECT 1 FROM items)")
        conn.commit()


@asynccontextmanager
async def lifespan(_: FastAPI):
    try:
        init_db()
        logger.info("Database is ready")
    except Exception:
        logger.exception("Database initialization failed")
        raise
    yield


app = FastAPI(title="Praktika API", version="1.0.0", lifespan=lifespan)


@app.get("/health")
def health():
    try:
        with psycopg.connect(DATABASE_URL, connect_timeout=3) as conn:
            conn.execute("SELECT 1")
        return {"status": "ok", "database": "ok"}
    except Exception as exc:
        logger.exception("Health check failed")
        raise HTTPException(status_code=503, detail="database unavailable") from exc


@app.get("/items")
def items():
    try:
        with psycopg.connect(DATABASE_URL, connect_timeout=3) as conn:
            rows = conn.execute("SELECT id, name, created_at FROM items ORDER BY id").fetchall()
        return [{"id": row[0], "name": row[1], "created_at": row[2].isoformat()} for row in rows]
    except Exception as exc:
        logger.exception("Items query failed")
        raise HTTPException(status_code=503, detail="database unavailable") from exc
