import json
import os
import re
import urllib.request
from fastapi import APIRouter, Depends
from pydantic import BaseModel
from sqlalchemy.orm import Session
from database import get_db
from models.order import Order
from models.product import Product

router = APIRouter(prefix="/api/chat", tags=["Chatbot"])

SHOP_INFO = (
    "Business: GVTex — Quality Textiles & Handlooms\n"
    "Address: Shop No 186, MGC Market, Near Boys High School, Chirala, Bapatla District, Andhra Pradesh - 523155\n"
    "Call: +91 8297610921 / +91 9291759532 | WhatsApp: +91 6300868164\n"
    "Hours: Open Daily 9:30 AM – 9:30 PM\n"
    "Delivery Time: AP (2–3 business days), TS/KA/TN (4–5 business days), Rest of India (6–7 business days).\n"
    "Delivery Fee: FREE delivery on orders above ₹999. Below ₹999: ₹40 (AP), ₹60 (TS/KA/TN), ₹90 (Rest of India).\n"
    "Payments: Razorpay (UPI, Cards, NetBanking, Wallets) and Cash on Delivery (COD).\n"
    "Order Tracking: Customers can track orders using their registered 10-digit mobile number on the Track Order page or by typing their 10-digit number here."
)


class ChatRequest(BaseModel):
    message: str


def _rule_based_reply(msg: str, db: Session) -> str:
    q = msg.lower().strip()

    # 1. Phone number -> Live Order Lookup
    phone_match = re.search(r"\b\d{10}\b", q)
    if phone_match:
        phone = phone_match.group(0)
        orders = (
            db.query(Order)
            .filter(Order.customer_phone == phone)
            .order_by(Order.created_at.desc())
            .all()
        )
        if orders:
            latest = orders[0]
            return (
                f"Order #{latest.id} for {phone} is currently: {latest.status} "
                f"(Total: ₹{latest.grand_total:.0f}, Payment: {latest.payment_status or 'Unpaid'})."
            )
        return f"No orders found for mobile number {phone}."

    # 2. Order Tracking Intent
    if any(
        k in q
        for k in [
            "track",
            "where is my order",
            "where is my parcel",
            "order status",
            "has my order",
            "shipped",
            "parcel",
        ]
    ):
        return (
            "You can track your GVTex order using your registered 10-digit mobile number "
            "on the Track Order page (truck icon in the header), or type your 10-digit mobile number here."
        )

    # 3. Delivery Time Intent
    if any(
        k in q
        for k in [
            "delivery time",
            "how many days",
            "when will",
            "arrive",
            "expect delivery",
            "days does delivery",
        ]
    ):
        return (
            "Estimated delivery time depends on your pincode: "
            "Andhra Pradesh (2–3 business days), TS/KA/TN (4–5 business days), "
            "and Rest of India (6–7 business days)."
        )

    # 4. Free Delivery / Shipping Fee Intent
    if any(
        k in q
        for k in [
            "free delivery",
            "is delivery free",
            "delivery charge",
            "shipping charge",
            "shipping fee",
            "delivery fee",
        ]
    ):
        return (
            "Yes! We offer FREE delivery on orders above ₹999. "
            "For orders below ₹999, delivery is ₹40 in AP, ₹60 in TS/KA/TN, and ₹90 for the rest of India."
        )

    # 5. Payment Methods Intent
    if any(
        k in q
        for k in [
            "payment",
            "pay",
            "cod",
            "cash on delivery",
            "upi",
            "razorpay",
            "card",
        ]
    ):
        return (
            "We accept Razorpay (UPI, Credit/Debit Cards, NetBanking, Wallets) "
            "and Cash on Delivery (COD)."
        )

    # 6. Shop Address & Contact Intent
    if any(
        k in q
        for k in [
            "address",
            "chirala",
            "showroom",
            "phone",
            "contact",
            "whatsapp",
            "number",
            "hours",
        ]
    ):
        return (
            "Our showroom is at Shop No 186, MGC Market, Near Boys High School, "
            "Chirala, Bapatla District, Andhra Pradesh - 523155 (Open 9:30 AM – 9:30 PM). "
            "Call: +91 8297610921 / +91 9291759532 | WhatsApp: +91 6300868164."
        )

    # 7. Product & Recommendation Lookup from Live DB
    products = db.query(Product).all()
    if any(
        k in q
        for k in [
            "recommend",
            "what products",
            "what do you sell",
            "sell",
            "catalog",
            "all products",
        ]
    ):
        lines = [
            f"• {p.name} ({p.category}) — ₹{p.price:.0f}"
            for p in products[:5]
        ]
        return "Here are some popular GVTex products:\n" + "\n".join(lines)

    words = [w for w in re.findall(r"[a-z]+", q) if len(w) > 2]
    matches = [
        p
        for p in products
        if any(
            w in p.name.lower()
            or w in p.category.lower()
            or w in p.description.lower()
            for w in words
        )
    ]
    if matches:
        lines = [
            f"• {p.name} ({p.category}) — ₹{p.price:.0f} | Sizes: {', '.join(p.sizes)}"
            for p in matches[:5]
        ]
        return "Here is what we have in stock:\n" + "\n".join(lines)

    return (
        "I can help you with GVTex products, prices, sizes, delivery time, "
        "free delivery (₹999+), payment methods, or order tracking. "
        "What would you like to know?"
    )


@router.post("")
def chat(payload: ChatRequest, db: Session = Depends(get_db)):
    api_key = (
        os.getenv("LLM_API_KEY") or os.getenv("GEMINI_API_KEY") or ""
    ).strip()
    model = os.getenv("LLM_MODEL", "gemini-2.5-flash-lite").strip()
    if api_key:
        try:
            products = db.query(Product).limit(25).all()
            catalog = "\n".join(
                f"- {p.name} ({p.category}): ₹{p.price:.0f}, {p.unit}, Sizes: {', '.join(p.sizes)}"
                for p in products
            )
            prompt = (
                f"You are GVTex Assistant. Answer ONLY the exact question asked, concisely and politely. "
                f"Never repeat a welcome greeting. Never invent prices or order statuses.\n\n"
                f"{SHOP_INFO}\n\n"
                f"Live Catalog:\n{catalog}\n\n"
                f"Customer question: {payload.message}"
            )
            req_body = json.dumps({
                "contents": [{"parts": [{"text": prompt}]}]
            }).encode("utf-8")
            url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={api_key}"
            req = urllib.request.Request(
                url,
                data=req_body,
                headers={"Content-Type": "application/json"},
                method="POST",
            )
            with urllib.request.urlopen(req, timeout=10) as resp:
                data = json.loads(resp.read().decode("utf-8"))
                reply = data["candidates"][0]["content"]["parts"][0]["text"]
                return {"reply": reply, "source": "gemini"}
        except Exception:
            pass

    return {"reply": _rule_based_reply(payload.message, db), "source": "db"}
