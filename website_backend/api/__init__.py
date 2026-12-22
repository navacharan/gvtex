from api.products import router as products_router
from api.cart import router as cart_router
from api.orders import router as orders_router
from api.admin import router as admin_router
from api.customers import router as customers_router
from api.categories import router as categories_router
from api.payments import router as payments_router
from api.favorites import router as favorites_router
from api.chat import router as chat_router
from api.rewards import router as rewards_router

__all__ = [
    "products_router",
    "cart_router",
    "orders_router",
    "admin_router",
    "customers_router",
    "categories_router",
    "payments_router",
    "favorites_router",
    "chat_router",
    "rewards_router",
]
