from typing import List
from fastapi import HTTPException
from sqlalchemy.orm import Session, joinedload
from models.cart import CartItem
from models.product import Product
from schemas.cart import CartAddRequest, CartUpdateRequest


def get_cart(db: Session, session_id: str) -> List[CartItem]:
    return (
        db.query(CartItem)
        .options(joinedload(CartItem.product))
        .filter(CartItem.session_id == session_id)
        .all()
    )


def add_to_cart(db: Session, payload: CartAddRequest) -> CartItem:
    product = db.query(Product).filter(Product.id == payload.product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    existing = (
        db.query(CartItem)
        .filter(
            CartItem.session_id == payload.session_id,
            CartItem.product_id == payload.product_id,
            CartItem.selected_size == payload.selected_size,
            CartItem.selected_color == payload.selected_color,
        )
        .first()
    )
    if existing:
        existing.quantity += payload.quantity
        if payload.customer_name:
            existing.customer_name = payload.customer_name
        if payload.customer_phone:
            existing.customer_phone = payload.customer_phone
        if payload.customer_address:
            existing.customer_address = payload.customer_address
        db.commit()
        db.refresh(existing)
        return existing

    item = CartItem(**payload.model_dump())
    db.add(item)
    db.commit()
    db.refresh(item)
    return item


def update_cart_item(db: Session, item_id: int, payload: CartUpdateRequest) -> dict:
    item = db.query(CartItem).filter(CartItem.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail="Cart item not found")
    if payload.quantity == 0:
        db.delete(item)
        db.commit()
        return {"deleted": True, "id": item_id}
    item.quantity = payload.quantity
    db.commit()
    db.refresh(item)
    return {"updated": True, "id": item_id, "quantity": item.quantity}


def delete_cart_item(db: Session, item_id: int) -> dict:
    item = db.query(CartItem).filter(CartItem.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail="Cart item not found")
    db.delete(item)
    db.commit()
    return {"deleted": True, "id": item_id}


def admin_list_all_carts(db: Session) -> List[CartItem]:
    return (
        db.query(CartItem)
        .options(joinedload(CartItem.product))
        .order_by(CartItem.updated_at.desc())
        .all()
    )
