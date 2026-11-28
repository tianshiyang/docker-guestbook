from redis.asyncio import Redis

from guestbook.core.config import get_settings

_client: Redis | None = None


def get_redis() -> Redis:
    """获取 Redis 客户端，应用 lifespan 中初始化与释放。"""
    if _client is None:
        raise RuntimeError("Redis 客户端尚未初始化，请检查应用 lifespan")
    return _client


async def init_redis() -> None:
    """应用启动时创建 Redis 客户端。"""
    global _client
    if _client is None:
        _client = Redis.from_url(get_settings().redis_url, decode_responses=True)


async def close_redis() -> None:
    """应用退出时关闭 Redis 连接。"""
    global _client
    if _client is not None:
        await _client.aclose()
        _client = None
