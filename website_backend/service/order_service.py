from typing import List
from fastapi import HTTPException
from sqlalchemy.orm import Session, joinedload
from models.cart import CartItem
from models.order import Order, OrderItem
from models.reward import RewardAccount, RewardTransaction
from schemas.order import OrderCreate, OrderStatusUpdate


def _delivery_fee_for_pincode(pincode: str, subtotal: float) -> float:
    if subtotal >= 999:
        return 0.0
    p = pincode.strip()
    if p.startswith(("51", "52", "53")):
        return 40.0
    if p.startswith(("50", "56", "60", "61", "62", "63", "64")):
        return 60.0
    return 90.0


def create_order(db: Session, payload: OrderCreate) -> Order:
    if not payload.items:
        raise HTTPException(status_code=400, detail="Order must contain items")

    subtotal = sum(i.unit_price * i.quantity for i in payload.items)
    delivery_fee = _delivery_fee_for_pincode(payload.pincode, subtotal)
    grand_total = subtotal + delivery_fee

    order = Order(
        customer_name=payload.customer_name,
        customer_phone=payload.customer_phone,
        address=payload.address,
        city=payload.city,
        pincode=payload.pincode,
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

    # Award loyalty points (1 pt per ₹100, min 1 pt) without duplicate credits
    earned = max(1, int(grand_total // 100))
    already_credited = (
        db.query(RewardTransaction)
        .filter(RewardTransaction.order_id == order.id)
        .first()
    )
    if not already_credited:
        acc = (
            db.query(RewardAccount)
            .filter(RewardAccount.phone == payload.customer_phone)
            .first()
        )
        if not acc:
            suffix = payload.customer_phone[-4:] if len(payload.customer_phone) >= 4 else "0000"
            acc = RewardAccount(
                phone=payload.customer_phone,
                points=0,
                referral_code=f"GVTEX{suffix}",
            )
            db.add(acc)
            db.flush()
        acc.points += earned
        db.add(
            RewardTransaction(
                phone=payload.customer_phone,
                points_delta=earned,
                reason=f"Earned from Order #{order.id}",
                order_id=order.id,
            )
        )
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
