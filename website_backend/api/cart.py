from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from database import get_db
from schemas.cart import CartAddRequest, CartItemOut, CartUpdateRequest
from service import cart_service

router = APIRouter(tags=["Cart"])


@router.get("/api/cart/{session_id}", response_model=List[CartItemOut])
def get_cart(session_id: str, db: Session = Depends(get_db)):
    return cart_service.get_cart(db, session_id)


@router.post("/api/cart", response_model=CartItemOut, status_code=201)
def add_to_cart(payload: CartAddRequest, db: Session = Depends(get_db)):
    return cart_service.add_to_cart(db, payload)


@router.put("/api/cart/{item_id}")
def update_cart_item(
    item_id: int, payload: CartUpdateRequest, db: Session = Depends(get_db)
):
    return cart_service.update_cart_item(db, item_id, payload)


@router.delete("/api/cart/{item_id}")
def delete_cart_item(item_id: int, db: Session = Depends(get_db)):
    return cart_service.delete_cart_item(db, item_id)


@router.get("/api/admin/carts", response_model=List[CartItemOut])
def admin_list_all_carts(db: Session = Depends(get_db)):
    return cart_service.admin_list_all_carts(db)
