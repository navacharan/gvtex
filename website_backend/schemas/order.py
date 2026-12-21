from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


class OrderItemCreate(BaseModel):
    product_id: str
    product_name: str
    selected_size: str
    selected_color: str
    quantity: int = Field(ge=1)
    unit_price: float = Field(gt=0)


class OrderCreate(BaseModel):
    session_id: Optional[str] = None
    customer_name: str
    customer_phone: str
    address: str
    city: str
    pincode: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    payment_method: str
    payment_status: str = "Unpaid"
    payment_id: Optional[str] = None
    items: List[OrderItemCreate]


class OrderItemOut(OrderItemCreate):
    id: int

    class Config:
        from_attributes = True


class OrderOut(BaseModel):
    id: int
    customer_name: str
    customer_phone: str
    address: str
    city: str
    pincode: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    payment_method: str
    payment_status: str = "Unpaid"
    payment_id: Optional[str] = None
    subtotal: float
    delivery_fee: float
    grand_total: float
    status: str
    created_at: datetime
    items: List[OrderItemOut]

    class Config:
        from_attributes = True


class OrderStatusUpdate(BaseModel):
    status: str
