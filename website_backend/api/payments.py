import hashlib
import hmac
import json
import os
import urllib.request
import base64
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

router = APIRouter(prefix="/api/payments", tags=["Payments"])


class CreatePaymentOrderRequest(BaseModel):
    amount_inr: float = Field(gt=0)
    receipt: str = "gvtex_order"


class VerifyPaymentRequest(BaseModel):
    razorpay_order_id: str
    razorpay_payment_id: str
    razorpay_signature: str


@router.post("/create-order")
def create_razorpay_order(payload: CreatePaymentOrderRequest):
    key_id = os.getenv("RAZORPAY_KEY_ID", "")
    key_secret = os.getenv("RAZORPAY_KEY_SECRET", "")
    if not key_id or not key_secret or key_id == "your_key_id_here":
        raise HTTPException(
            status_code=500, detail="Razorpay keys not configured in .env"
        )

    amount_paise = int(round(payload.amount_inr * 100))
    body = json.dumps({
        "amount": amount_paise,
        "currency": "INR",
        "receipt": payload.receipt,
    }).encode("utf-8")

    auth = base64.b64encode(f"{key_id}:{key_secret}".encode()).decode()
    req = urllib.request.Request(
        "https://api.razorpay.com/v1/orders",
        data=body,
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Basic {auth}",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            return {"order_id": data["id"], "amount": data["amount"], "key_id": key_id}
    except Exception as e:
        raise HTTPException(status_code=502, detail=f"Razorpay error: {e}")


@router.post("/verify")
def verify_razorpay_payment(payload: VerifyPaymentRequest):
    key_secret = os.getenv("RAZORPAY_KEY_SECRET", "")
    msg = f"{payload.razorpay_order_id}|{payload.razorpay_payment_id}".encode()
    expected = hmac.new(key_secret.encode(), msg, hashlib.sha256).hexdigest()
    if not hmac.compare_digest(expected, payload.razorpay_signature):
        raise HTTPException(status_code=400, detail="Invalid payment signature")
    return {"verified": True, "payment_id": payload.razorpay_payment_id}
