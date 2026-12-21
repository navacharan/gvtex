from api.products import router as products_router
from api.cart import router as cart_router
from api.orders import router as orders_router
from api.admin import router as admin_router
from api.customers import router as customers_router
from api.categories import router as categories_router

__all__ = [
    "products_router",
    "cart_router",
    "orders_router",
    "admin_router",
    "customers_router",
    "categories_router",
]
