from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api import (
    admin_router,
    cart_router,
    categories_router,
    customers_router,
    orders_router,
    products_router,
)
from database import Base, SessionLocal, engine, ensure_database_exists
from seed import seed_products

app = FastAPI(title="gvtex API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def on_startup() -> None:
    ensure_database_exists()
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        seed_products(db)
    finally:
        db.close()


@app.get("/health")
def health():
    return {"status": "ok", "service": "gvtex-backend"}


app.include_router(products_router)
app.include_router(cart_router)
app.include_router(orders_router)
app.include_router(admin_router)
app.include_router(customers_router)
app.include_router(categories_router)
