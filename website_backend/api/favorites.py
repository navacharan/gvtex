from typing import Optional
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session, joinedload
from database import get_db
from models.favorite import Favorite

router = APIRouter(tags=["Favorites"])


class FavoriteToggleRequest(BaseModel):
    session_id: str
    product_id: str
    customer_name: Optional[str] = None
    customer_phone: Optional[str] = None


@router.get("/api/favorites/{session_id}")
def get_favorites(session_id: str, db: Session = Depends(get_db)):
    return (
        db.query(Favorite)
        .options(joinedload(Favorite.product))
        .filter(Favorite.session_id == session_id)
        .order_by(Favorite.created_at.desc())
        .all()
    )


@router.post("/api/favorites/toggle")
def toggle_favorite(payload: FavoriteToggleRequest, db: Session = Depends(get_db)):
    existing = (
        db.query(Favorite)
        .filter(
            Favorite.session_id == payload.session_id,
            Favorite.product_id == payload.product_id,
        )
        .first()
    )
    if existing:
        db.delete(existing)
        db.commit()
        return {"favorited": False, "product_id": payload.product_id}

    fav = Favorite(**payload.model_dump())
    db.add(fav)
    db.commit()
    return {"favorited": True, "product_id": payload.product_id}


@router.get("/api/admin/favorites")
def admin_list_favorites(db: Session = Depends(get_db)):
    return (
        db.query(Favorite)
        .options(joinedload(Favorite.product))
        .order_by(Favorite.created_at.desc())
        .all()
    )


@router.delete("/api/favorites/{fav_id}")
def delete_favorite(fav_id: int, db: Session = Depends(get_db)):
    fav = db.query(Favorite).filter(Favorite.id == fav_id).first()
    if not fav:
        raise HTTPException(status_code=404, detail="Favorite not found")
    db.delete(fav)
    db.commit()
    return {"deleted": True, "id": fav_id}
