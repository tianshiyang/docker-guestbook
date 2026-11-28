from sqlalchemy import Row, select
from sqlalchemy.ext.asyncio import AsyncSession

from guestbook.modules.message.model.entity import Message
from guestbook.modules.user.model.entity import User


class MessageRepository:
    """留言表数据访问，只做数据增删改查。"""

    def __init__(self, db: AsyncSession) -> None:
        self.db = db

    def add(self, message: Message) -> None:
        """把新留言加入会话，等待请求结束时提交。"""
        self.db.add(message)

    async def list_with_username(self) -> list[Row[Message, str]]:
        """联表查询全部留言及其作者用户名，新的排在前面。"""
        statement = (
            select(Message, User.username)
            .join(User, User.id == Message.user_id)
            .order_by(Message.id.desc())
        )
        rows = await self.db.execute(statement)
        return list(rows.all())
