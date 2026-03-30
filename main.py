from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Query

from database import get_connection, init_db
from schemas import (
    ItemCreateRequest,
    ItemCreateResponse,
    ItemListResponse,
    ItemResponse,
)


@asynccontextmanager
async def lifespan(_app: FastAPI):
    init_db()
    yield


app = FastAPI(
    title="Items API",
    description="API para leer y escribir ítems en una base de datos SQLite.",
    version="1.0.0",
    lifespan=lifespan,
)


@app.post("/items", response_model=ItemCreateResponse, status_code=201)
def create_items(body: ItemCreateRequest):
    """Agrega uno o más ítems a la tabla."""
    conn = get_connection()
    created: list[ItemResponse] = []
    try:
        for item in body.items:
            cursor = conn.execute(
                "INSERT INTO items (name, price) VALUES (?, ?)",
                (item.name, item.price),
            )
            row = conn.execute(
                "SELECT id, name, price, created_at FROM items WHERE id = ?",
                (cursor.lastrowid,),
            ).fetchone()
            created.append(ItemResponse(**dict(row)))
        conn.commit()
    except Exception as exc:
        conn.rollback()
        raise HTTPException(status_code=500, detail=str(exc))
    finally:
        conn.close()

    return ItemCreateResponse(inserted=len(created), items=created)


@app.get("/items", response_model=ItemListResponse)
def read_items(
    skip: int = Query(0, ge=0, description="Filas a saltar"),
    limit: int = Query(100, ge=1, le=1000, description="Máximo de filas"),
):
    """Lee los ítems almacenados en la tabla."""
    conn = get_connection()
    rows = conn.execute(
        "SELECT id, name, price, created_at FROM items ORDER BY id LIMIT ? OFFSET ?",
        (limit, skip),
    ).fetchall()
    conn.close()
    items = [ItemResponse(**dict(r)) for r in rows]
    return ItemListResponse(count=len(items), items=items)


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
