from sqlalchemy.orm import Session
from models.category import Category
from models.product import Product

DEFAULT_CATEGORIES = [
    "Blankets",
    "Towels",
    "Lungies",
    "Dhoti",
    "Panchas",
    "Kerchiefs",
]

INITIAL_PRODUCTS = [
    {
        "id": "blk-01",
        "name": "Royal Mink Double Blanket",
        "category": "Blankets",
        "price": 1299,
        "original_price": 1799,
        "unit": "1 Piece (220 x 240 cm)",
        "fabric": "100% Super Soft Microfiber",
        "description": "Ultra-plush, warm, and lightweight double-bed mink blanket.",
        "sizes": ["Single", "Double", "King"],
        "colors": ["Maroon", "Navy Blue", "Camel"],
        "badge": "Bestseller",
        "swatch_color": "#7F1D1D",
        "icon_name": "bed",
        "image_url": "https://images.unsplash.com/photo-1580301762395-21ce84d00bc6?auto=format&fit=crop&w=600&q=80",
    },
    {
        "id": "blk-02",
        "name": "Pure Cotton Thermal Blanket",
        "category": "Blankets",
        "price": 749,
        "original_price": 999,
        "unit": "1 Piece",
        "fabric": "100% Breathable Cotton",
        "description": "All-season waffle-weave cotton blanket.",
        "sizes": ["Single", "Double"],
        "colors": ["Cream", "Sky Blue", "Olive"],
        "swatch_color": "#0F766E",
        "icon_name": "layers",
    },
    {
        "id": "twl-01",
        "name": "Combed Cotton Bath Towel",
        "category": "Towels",
        "price": 399,
        "original_price": 549,
        "unit": "1 Piece (75 x 150 cm)",
        "fabric": "500 GSM Pure Combed Cotton",
        "description": "High-absorbency, quick-dry bath towel.",
        "sizes": ["Standard", "Jumbo"],
        "colors": ["White", "Teal", "Charcoal", "Mustard"],
        "badge": "Top Rated",
        "swatch_color": "#0369A1",
        "icon_name": "dry_cleaning",
        "image_url": "https://images.unsplash.com/photo-1616627561950-9f746e330187?auto=format&fit=crop&w=600&q=80",
    },
    {
        "id": "twl-02",
        "name": "Family Hand Towel Set",
        "category": "Towels",
        "price": 299,
        "original_price": 399,
        "unit": "Pack of 4",
        "fabric": "100% Soft Terry Cotton",
        "description": "Soft and absorbent hand towels for daily use.",
        "sizes": ["40 x 60 cm"],
        "colors": ["Assorted"],
        "swatch_color": "#4338CA",
        "icon_name": "clean_hands",
    },
    {
        "id": "lng-01",
        "name": "Classic Checkered Cotton Lungi",
        "category": "Lungies",
        "price": 279,
        "original_price": 350,
        "unit": "1 Piece (2.10 Meters)",
        "fabric": "100% Pure Handloom Cotton",
        "description": "Breathable, colorfast traditional checkered lungi.",
        "sizes": ["Free Size (2.10m)"],
        "colors": ["Blue Checks", "Green Checks", "Brown Checks"],
        "badge": "Popular",
        "swatch_color": "#1D4ED8",
        "icon_name": "checkroom",
        "image_url": "https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&fit=crop&w=600&q=80",
    },
    {
        "id": "dht-01",
        "name": "Kasavu Zari Border Dhoti",
        "category": "Dhoti",
        "price": 599,
        "original_price": 799,
        "unit": "1 Piece (4 Meters)",
        "fabric": "Pure Cotton with Gold Zari",
        "description": "Traditional white dhoti with rich gold zari border.",
        "sizes": ["Double (4.0m)", "Single (2.0m)"],
        "colors": ["Pure White / Gold", "Cream / Gold"],
        "badge": "Festive",
        "swatch_color": "#B45309",
        "icon_name": "auto_awesome",
        "image_url": "https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=600&q=80",
    },
    {
        "id": "pnc-01",
        "name": "Traditional Temple Border Pancha",
        "category": "Panchas",
        "price": 349,
        "original_price": 450,
        "unit": "1 Piece (1.8 Meters)",
        "fabric": "100% Handloom Cotton",
        "description": "Authentic South Indian pancha with fine temple border.",
        "sizes": ["Standard (1.8m)"],
        "colors": ["White / Red Border", "White / Green Border"],
        "swatch_color": "#991B1B",
        "icon_name": "style",
    },
    {
        "id": "krc-01",
        "name": "Men's Cotton Kerchief Pack",
        "category": "Kerchiefs",
        "price": 199,
        "original_price": 280,
        "unit": "Pack of 6",
        "fabric": "100% Fine Egyptian Cotton",
        "description": "Crisp, soft, and highly absorbent cotton handkerchiefs.",
        "sizes": ["45 x 45 cm"],
        "colors": ["White & Pastel Borders"],
        "badge": "Value Pack",
        "swatch_color": "#047857",
        "icon_name": "grid_view",
        "image_url": "https://images.unsplash.com/photo-1598033129183-c4f50c736f10?auto=format&fit=crop&w=600&q=80",
    },
]


def seed_products(db: Session) -> None:
    if db.query(Category).count() == 0:
        for name in DEFAULT_CATEGORIES:
            db.add(Category(name=name))
        db.commit()
    if db.query(Product).count() > 0:
        return
    for item in INITIAL_PRODUCTS:
        db.add(Product(**item))
    db.commit()
