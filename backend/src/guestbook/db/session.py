from collections.abc import AsyncGenerator
from functools import lru_cache

from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from guestbook.core.config import get_settings


@lru_cache(maxsize=1)
def get_engine() -> AsyncEngine:
    """获取 MySQL 异步引擎，整个应用共用一个连接池。"""
    return create_async_engine(get_settings().database_url)


@lru_cache(maxsize=1)
def get_session_factory() -> async_sessionmaker[AsyncSession]:
    """获取会话工厂，用来创建会话。"""
    return async_sessionmaker(bind=get_engine(), autoflush=False, expire_on_commit=False)


async def get_db_session() -> AsyncGenerator[AsyncSession]:
    """依赖注入用的请求级会话，请求成功自动提交，异常自动回滚，结束自动关闭。"""
    session = get_session_factory()()
    try:
        yield session
        await session.commit()
    except Exception:
        await session.rollback()
        raise
    finally:
        await session.close()


async def dispose_engine() -> None:
    """释放连接池中的全部连接，应用退出时调用。"""
    await get_engine().dispose()
