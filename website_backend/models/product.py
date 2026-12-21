from datetime import datetime
from sqlalchemy import Boolean, Column, DateTime, Float, JSON, String, Text
from database import Base


class Product(Base):
    __tablename__ = "products"

    id = Column(String(64), primary_key=True, index=True)
    name = Column(String(160), nullable=False)
    category = Column(String(64), nullable=False, index=True)
    price = Column(Float, nullable=False)
    original_price = Column(Float, nullable=True)
    unit = Column(String(80), nullable=False)
    fabric = Column(String(120), nullable=False)
    description = Column(Text, nullable=False)
    sizes = Column(JSON, nullable=False, default=list)
    colors = Column(JSON, nullable=False, default=list)
    badge = Column(String(40), nullable=True)
    swatch_color = Column(String(16), nullable=False, default="#1B2A4A")
    icon_name = Column(String(64), nullable=False, default="checkroom")
    image_url = Column(Text, nullable=True)
    in_stock = Column(Boolean, nullable=False, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)
