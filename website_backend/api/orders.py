from typing import List, Optional
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from database import get_db
from schemas.order import OrderCreate, OrderOut, OrderStatusUpdate
from service import order_service

router = APIRouter(prefix="/api/orders", tags=["Orders"])


@router.post("", response_model=OrderOut, status_code=201)
def create_order(payload: OrderCreate, db: Session = Depends(get_db)):
    return order_service.create_order(db, payload)


@router.get("", response_model=List[OrderOut])
def list_orders(db: Session = Depends(get_db)):
    return order_service.list_orders(db)


@router.get("/track", response_model=List[OrderOut])
def track_orders(
    phone: Optional[str] = Query(default=None),
    order_id: Optional[int] = Query(default=None),
    db: Session = Depends(get_db),
):
    return order_service.track_orders(db, phone=phone, order_id=order_id)


@router.patch("/{order_id}/status", response_model=OrderOut)
def update_order_status(
    order_id: int, payload: OrderStatusUpdate, db: Session = Depends(get_db)
):
    return order_service.update_order_status(db, order_id, payload)
