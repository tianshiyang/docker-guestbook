from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI

from guestbook.api.v1.router import api_router
from guestbook.db.session import dispose_engine
from guestbook.http import register_exception_handlers
from guestbook.redis.client import close_redis, init_redis


def create_app() -> FastAPI:
    """创建并配置 FastAPI 应用。"""

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        """应用启动时初始化 Redis，退出时释放数据库连接池与 Redis 连接。"""
        await init_redis()
        try:
            yield
        finally:
            await dispose_engine()
            await close_redis()

    app = FastAPI(title="留言板后端", lifespan=lifespan)

    register_exception_handlers(app)
    app.include_router(api_router, prefix="/api")
    return app
