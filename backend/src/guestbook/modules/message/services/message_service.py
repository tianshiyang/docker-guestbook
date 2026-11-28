from redis.asyncio import Redis
from sqlalchemy.ext.asyncio import AsyncSession

from guestbook.http import BizException, ResponseCode
from guestbook.modules.message.constants import MESSAGE_VISIT_COUNT_KEY
from guestbook.modules.message.model.dto import MessageCreateDTO
from guestbook.modules.message.model.entity import Message
from guestbook.modules.message.model.vo import MessageVO
from guestbook.modules.message.repositories import MessageRepository
from guestbook.modules.user.repositories import UserRepository
from guestbook.redis.client import get_redis


class MessageService:
    """留言业务：发表留言、查询留言列表、统计访问次数。"""

    def __init__(self, db: AsyncSession) -> None:
        self.db = db
        self.redis: Redis = get_redis()
        self.message_repository = MessageRepository(db)
        self.user_repository = UserRepository(db)

    async def create_message(self, payload: MessageCreateDTO) -> MessageVO:
        """发表留言，作者不存在时抛出业务异常。"""
        user = await self.user_repository.find_by_id(payload.user_id)
        if user is None:
            raise BizException("作者不存在", code=ResponseCode.NOT_FOUND)

        message = Message(user_id=user.id, content=payload.content)
        self.message_repository.add(message)
        await self.db.flush()
        return MessageVO(
            id=message.id,
            user_id=user.id,
            username=user.username,
            content=message.content,
        )

    async def list_messages(self) -> list[MessageVO]:
        """查询全部留言，并累加一次访问次数。"""
        rows = await self.message_repository.list_with_username()
        await self.redis.incr(MESSAGE_VISIT_COUNT_KEY)
        return [
            MessageVO(
                id=row.Message.id,
                user_id=row.Message.user_id,
                username=row.username,
                content=row.Message.content,
            )
            for row in rows
        ]

    async def get_visit_count(self) -> int:
        """获取留言列表被访问的次数。"""
        count = await self.redis.get(MESSAGE_VISIT_COUNT_KEY)
        return int(count or 0)
