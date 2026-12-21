from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class ProductBase(BaseModel):
    name: str
    category: str
    price: float = Field(gt=0)
    original_price: Optional[float] = None
    unit: str
    fabric: str
    description: str
    sizes: List[str] = ["Free Size"]
    colors: List[str] = ["Standard"]
    badge: Optional[str] = None
    swatch_color: str = "#1B2A4A"
    icon_name: str = "checkroom"
    image_url: Optional[str] = None
    in_stock: bool = True


class ProductCreate(ProductBase):
    id: Optional[str] = None


class ProductUpdate(BaseModel):
    name: Optional[str] = None
    category: Optional[str] = None
    price: Optional[float] = Field(default=None, gt=0)
    original_price: Optional[float] = None
    unit: Optional[str] = None
    fabric: Optional[str] = None
    description: Optional[str] = None
    sizes: Optional[List[str]] = None
    colors: Optional[List[str]] = None
    badge: Optional[str] = None
    swatch_color: Optional[str] = None
    icon_name: Optional[str] = None
    image_url: Optional[str] = None
    in_stock: Optional[bool] = None


class ProductOut(ProductBase):
    id: str
    created_at: datetime

    class Config:
        from_attributes = True
