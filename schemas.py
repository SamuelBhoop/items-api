from datetime import datetime
from pydantic import BaseModel, Field


# ── Request models ──────────────────────────────────────────────

class ItemCreate(BaseModel):
    """Validates the body of a single item coming in a POST request."""
    name: str = Field(..., min_length=1, examples=["Laptop"])
    price: float = Field(..., gt=0, examples=[999.99])


class ItemCreateRequest(BaseModel):
    """Wraps one or more items so the POST endpoint accepts a list."""
    items: list[ItemCreate] = Field(..., min_length=1)


# ── Response models ─────────────────────────────────────────────

class ItemResponse(BaseModel):
    """Represents a single item returned by the API."""
    id: int
    name: str
    price: float
    created_at: datetime


class ItemListResponse(BaseModel):
    """Wraps the list of items returned by the GET endpoint."""
    count: int
    items: list[ItemResponse]


class ItemCreateResponse(BaseModel):
    """Returned after a successful POST to confirm inserted items."""
    inserted: int
    items: list[ItemResponse]
