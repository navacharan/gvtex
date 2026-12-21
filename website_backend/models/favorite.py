from datetime import datetime
from sqlalchemy import Column, DateTime, ForeignKey, Integer, String
from sqlalchemy.orm import relationship
from database import Base


class Favorite(Base):
    __tablename__ = "favorites"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    session_id = Column(String(64), nullable=False, index=True)
    product_id = Column(
        String(64), ForeignKey("products.id", ondelete="CASCADE"), nullable=False
    )
    customer_name = Column(String(120), nullable=True)
    customer_phone = Column(String(32), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    product = relationship("Product")
