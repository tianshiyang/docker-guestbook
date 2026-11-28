from sqlalchemy.ext.asyncio import AsyncSession

from guestbook.http import BizException, ResponseCode
from guestbook.modules.user.model.dto import UserCreateDTO
from guestbook.modules.user.model.entity import User
from guestbook.modules.user.model.vo import UserVO
from guestbook.modules.user.repositories import UserRepository


class UserService:
    """用户业务：创建用户、查询用户列表。"""

    def __init__(self, db: AsyncSession) -> None:
        self.db = db
        self.user_repository = UserRepository(db)

    async def create_user(self, payload: UserCreateDTO) -> UserVO:
        """创建用户，用户名重复时抛出业务异常。"""
        if await self.user_repository.find_by_username(payload.username):
            raise BizException("用户名已存在", code=ResponseCode.DUPLICATE)

        user = User(username=payload.username)
        self.user_repository.add(user)
        await self.db.flush()
        return UserVO.model_validate(user)

    async def list_users(self) -> list[UserVO]:
        """查询全部用户。"""
        users = await self.user_repository.list_all()
        return [UserVO.model_validate(user) for user in users]
