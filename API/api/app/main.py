from fastapi import FastAPI
from sqlalchemy import text
from app.db_sql import engine
from app.db_mongo import client

app = FastAPI(title="API Híbrida", version="0.1.0")


@app.get("/health")
def health():
    estado = {"mysql": "ok", "mongo": "ok"}
    try:
        with engine.connect() as c:
            c.execute(text("SELECT 1"))
    except Exception:
        estado["mysql"] = "error"
    try:
        client.admin.command("ping")
    except Exception:
        estado["mongo"] = "error"
    return estado