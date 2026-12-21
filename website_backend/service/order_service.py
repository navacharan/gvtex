from typing import List
from fastapi import HTTPException
from sqlalchemy.orm import Session, joinedload
from models.cart import CartItem
from models.order import Order, OrderItem
from schemas.order import OrderCreate, OrderStatusUpdate


def create_order(db: Session, payload: OrderCreate) -> Order:
    if not payload.items:
        raise HTTPException(status_code=400, detail="Order must contain items")

    subtotal = sum(i.unit_price * i.quantity for i in payload.items)
    delivery_fee = 0.0 if subtotal >= 999 else 60.0
    grand_total = subtotal + delivery_fee

    order = Order(
        customer_name=payload.customer_name,
        customer_phone=payload.customer_phone,
        address=payload.address,
        city=payload.city,
        pincode=payload.pincode,
        latitude=payload.latitude,
        longitude=payload.longitude,
        payment_method=payload.payment_method,
        payment_status=payload.payment_status,
        payment_id=payload.payment_id,
        subtotal=subtotal,
        delivery_fee=delivery_fee,
        grand_total=grand_total,
        status="Pending",
    )
    db.add(order)
    db.flush()

    for item in payload.items:
        db.add(
            OrderItem(
                order_id=order.id,
                product_id=item.product_id,
                product_name=item.product_name,
                selected_size=item.selected_size,
                selected_color=item.selected_color,
                quantity=item.quantity,
                unit_price=item.unit_price,
            )
        )

    if payload.session_id:
        db.query(CartItem).filter(
            CartItem.session_id == payload.session_id
        ).delete()

    db.commit()
    return (
        db.query(Order)
        .options(joinedload(Order.items))
        .filter(Order.id == order.id)
        .first()
    )


def list_orders(db: Session) -> List[Order]:
    return (
        db.query(Order)
        .options(joinedload(Order.items))
        .order_by(Order.created_at.desc())
        .all()
    )


def track_orders(
    db: Session, phone: str | None = None, order_id: int | None = None
) -> List[Order]:
    query = db.query(Order).options(joinedload(Order.items))
    if order_id is not None:
        query = query.filter(Order.id == order_id)
    elif phone:
        query = query.filter(Order.customer_phone == phone.strip())
    else:
        return []
    return query.order_by(Order.created_at.desc()).all()


def update_order_status(
    db: Session, order_id: int, payload: OrderStatusUpdate
) -> Order:
    order = (
        db.query(Order)
        .options(joinedload(Order.items))
        .filter(Order.id == order_id)
        .first()
    )
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")
    order.status = payload.status
    db.commit()
    db.refresh(order)
    return order
