from datetime import datetime
from sqlalchemy import Column, DateTime, ForeignKey, Integer, String
from sqlalchemy.orm import relationship
from database import Base


class CartItem(Base):
    __tablename__ = "cart_items"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    session_id = Column(String(64), nullable=False, index=True)
    product_id = Column(
        String(64), ForeignKey("products.id", ondelete="CASCADE"), nullable=False
    )
    selected_size = Column(String(64), nullable=False)
    selected_color = Column(String(64), nullable=False)
    quantity = Column(Integer, nullable=False, default=1)
    customer_name = Column(String(120), nullable=True)
    customer_phone = Column(String(32), nullable=True)
    customer_address = Column(String(300), nullable=True)
    updated_at = Column(
        DateTime, default=datetime.utcnow, onupdate=datetime.utcnow
    )

    product = relationship("Product")
