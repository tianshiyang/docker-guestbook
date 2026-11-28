"""版本化路由聚合。"""

from fastapi import APIRouter

from guestbook.modules.message.router import router as message_router
from guestbook.modules.user.router import router as user_router

api_router = APIRouter()
api_router.include_router(user_router)
api_router.include_router(message_router)
