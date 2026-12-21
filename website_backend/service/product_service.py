import uuid
from typing import List, Optional
from fastapi import HTTPException
from sqlalchemy.orm import Session
from models.product import Product
from schemas.product import ProductCreate, ProductUpdate


def list_products(
    db: Session,
    category: Optional[str] = None,
    q: Optional[str] = None,
) -> List[Product]:
    query = db.query(Product)
    if category and category.lower() != "all":
        query = query.filter(Product.category == category)
    if q:
        pattern = f"%{q.strip()}%"
        query = query.filter(
            Product.name.ilike(pattern)
            | Product.category.ilike(pattern)
            | Product.fabric.ilike(pattern)
        )
    return query.order_by(Product.created_at.desc()).all()


def get_product(db: Session, product_id: str) -> Product:
    product = db.query(Product).filter(Product.id == product_id).first()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
    return product


def create_product(db: Session, payload: ProductCreate) -> Product:
    data = payload.model_dump()
    if not data.get("id"):
        data["id"] = f"prd-{uuid.uuid4().hex[:8]}"
    product = Product(**data)
    db.add(product)
    db.commit()
    db.refresh(product)
    return product


def update_product(
    db: Session, product_id: str, payload: ProductUpdate
) -> Product:
    product = get_product(db, product_id)
    for key, value in payload.model_dump(exclude_unset=True).items():
        setattr(product, key, value)
    db.commit()
    db.refresh(product)
    return product


def delete_product(db: Session, product_id: str) -> dict:
    product = get_product(db, product_id)
    db.delete(product)
    db.commit()
    return {"deleted": True, "id": product_id}
