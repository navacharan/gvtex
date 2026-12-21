from datetime import datetime
from typing import Optional
from pydantic import BaseModel, Field
from schemas.product import ProductOut


class CartAddRequest(BaseModel):
    session_id: str
    product_id: str
    selected_size: str
    selected_color: str
    quantity: int = Field(default=1, ge=1)
    customer_name: Optional[str] = None
    customer_phone: Optional[str] = None
    customer_address: Optional[str] = None


class CartUpdateRequest(BaseModel):
    quantity: int = Field(ge=0)


class CartItemOut(BaseModel):
    id: int
    session_id: str
    product_id: str
    selected_size: str
    selected_color: str
    quantity: int
    customer_name: Optional[str] = None
    customer_phone: Optional[str] = None
    customer_address: Optional[str] = None
    updated_at: datetime
    product: ProductOut

    class Config:
        from_attributes = True
