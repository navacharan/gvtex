from datetime import datetime
from sqlalchemy import Column, DateTime, Float, ForeignKey, Integer, String, Text
from sqlalchemy.orm import relationship
from database import Base


class Order(Base):
    __tablename__ = "orders"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    customer_name = Column(String(120), nullable=False)
    customer_phone = Column(String(32), nullable=False)
    address = Column(Text, nullable=False)
    city = Column(String(80), nullable=False)
    pincode = Column(String(16), nullable=False)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    payment_method = Column(String(64), nullable=False)
    payment_status = Column(String(32), nullable=False, default="Unpaid")
    payment_id = Column(String(80), nullable=True)
    subtotal = Column(Float, nullable=False)
    delivery_fee = Column(Float, nullable=False)
    grand_total = Column(Float, nullable=False)
    status = Column(String(40), nullable=False, default="Pending")
    created_at = Column(DateTime, default=datetime.utcnow)

    items = relationship(
        "OrderItem", back_populates="order", cascade="all, delete-orphan"
    )


class OrderItem(Base):
    __tablename__ = "order_items"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    order_id = Column(
        Integer, ForeignKey("orders.id", ondelete="CASCADE"), nullable=False
    )
    product_id = Column(String(64), nullable=False)
    product_name = Column(String(160), nullable=False)
    selected_size = Column(String(64), nullable=False)
    selected_color = Column(String(64), nullable=False)
    quantity = Column(Integer, nullable=False)
    unit_price = Column(Float, nullable=False)

    order = relationship("Order", back_populates="items")
