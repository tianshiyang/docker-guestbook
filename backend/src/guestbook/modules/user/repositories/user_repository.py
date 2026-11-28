from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from guestbook.modules.user.model.entity import User


class UserRepository:
    """用户表数据访问，只做数据增删改查。"""

    def __init__(self, db: AsyncSession) -> None:
        self.db = db

    async def find_by_id(self, user_id: int) -> User | None:
        """按主键查询用户。"""
        return await self.db.get(User, user_id)

    async def find_by_username(self, username: str) -> User | None:
        """按用户名查询用户。"""
        statement = select(User).where(User.username == username)
        return await self.db.scalar(statement)

    async def list_all(self) -> list[User]:
        """查询全部用户，按 ID 排列。"""
        statement = select(User).order_by(User.id)
        users = await self.db.scalars(statement)
        return list(users.all())

    def add(self, user: User) -> None:
        """把新用户加入会话，等待请求结束时提交。"""
        self.db.add(user)
