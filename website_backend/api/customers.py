import hashlib
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db
from models.customer import Customer
from schemas.customer import CustomerLogin, CustomerOut, CustomerRegister

router = APIRouter(prefix="/api/customers", tags=["Customers"])


def _hash_password(password: str) -> str:
    return hashlib.sha256(password.encode("utf-8")).hexdigest()


@router.post("/register", response_model=CustomerOut, status_code=201)
def register_customer(payload: CustomerRegister, db: Session = Depends(get_db)):
    phone = payload.phone.strip()
    existing = db.query(Customer).filter(Customer.phone == phone).first()
    if existing:
        raise HTTPException(
            status_code=400, detail="Phone number already registered"
        )
    customer = Customer(
        name=payload.name.strip(),
        phone=phone,
        password_hash=_hash_password(payload.password),
    )
    db.add(customer)
    db.commit()
    db.refresh(customer)
    return customer


@router.post("/login", response_model=CustomerOut)
def login_customer(payload: CustomerLogin, db: Session = Depends(get_db)):
    phone = payload.phone.strip()
    customer = db.query(Customer).filter(Customer.phone == phone).first()
    if not customer or customer.password_hash != _hash_password(payload.password):
        raise HTTPException(
            status_code=401, detail="Invalid phone number or password"
        )
    return customer
