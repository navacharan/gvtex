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
    "Shop: gvtex — Quality Textiles & Handlooms\n"
    "Address: Shop No 186, MGC Market, Near Boys High School, Chirala, Bapatla District, Andhra Pradesh - 523155\n"
    "Phone / WhatsApp: +91 8297610921\n"
    "Hours: Open Daily 9:30 AM – 9:30 PM\n"
    "Free Delivery: Orders above ₹999 (otherwise ₹60)\n"
    "Sizes: Bedsheets (6x4, 6x5, 6x6, 7x7, 9x9), Bed Covers (up to 6x6), Towels (30x60, 36x72)\n"
    "Sourcing: Towels from Erode, Bedsheets from Panipat, Pillows by Moonlight, Lungies & Kerchiefs from Tamil Nadu (Sangumark/Shangumark), plus Marriage Items (Dhoti, Velvet Shawl, Wedding Ceremony Screen / Tera Chapalu)."
)


class ChatRequest(BaseModel):
    message: str


def _rule_based_reply(msg: str, db: Session) -> str:
    q = msg.lower().strip()

    # Check if user typed a 10-digit phone or order ID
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
            return f"Order #{latest.id} for {phone} is currently: {latest.status} (Total: ₹{latest.grand_total:.0f}, Payment: {latest.payment_status})."
        return f"No orders found for phone {phone}."

    if any(w in q for w in ["address", "location", "where", "chirala", "shop"]):
        return "Our showroom is at Shop No 186, MGC Market, Near Boys High School, Chirala, Bapatla District, Andhra Pradesh - 523155. Open daily 9:30 AM – 9:30 PM."

    if any(w in q for w in ["phone", "contact", "whatsapp", "call", "number"]):
        return "You can call or WhatsApp us at +91 8297610921 (9:30 AM – 9:30 PM)."

    if any(w in q for w in ["delivery", "shipping", "free"]):
        return "We offer FREE delivery on all orders above ₹999! For orders below ₹999, delivery is ₹60."

    if any(w in q for w in ["bedsheet", "bed cover", "size"]):
        return "Bedsheets are available in 6x4, 6x5, 6x6, 7x7, and 9x9 sizes (with or without pillow covers). Bed Covers are available up to 6x6, and Towels in 30x60 and 36x72."

    # Search live products
    products = db.query(Product).all()
    matches = [
        p
        for p in products
        if any(word in p.name.lower() or word in p.category.lower() for word in q.split() if len(word) > 2)
    ]
    if matches:
        lines = [f"• {p.name} ({p.category}) — ₹{p.price:.0f}" for p in matches[:5]]
        return "Here is what we have in stock:\n" + "\n".join(lines)

    return (
        "Welcome to gvtex! Ask me about:\n"
        "• Product prices (Blankets, Towels, Bedsheets, Lungies, Kerchiefs, Marriage Items)\n"
        "• Sizes (Bedsheets 6x4–9x9, Towels 30x60 & 36x72)\n"
        "• Order tracking (send your 10-digit phone number)\n"
        "• Shop address & WhatsApp (+91 8297610921)"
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
                f"- {p.name} ({p.category}): ₹{p.price:.0f}, {p.unit}, {p.fabric}"
                for p in products
            )
            prompt = (
                f"You are the helpful shopping assistant for gvtex.\n{SHOP_INFO}\n\n"
                f"Live Catalog:\n{catalog}\n\n"
                f"Customer question: {payload.message}\n"
                f"Reply concisely and politely."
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
