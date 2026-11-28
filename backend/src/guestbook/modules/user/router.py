"""用户接口。"""

from fastapi import APIRouter

from guestbook.common.dependencies import DbSession
from guestbook.http import BaseResponse
from guestbook.modules.user.model.dto import UserCreateDTO
from guestbook.modules.user.model.vo import UserVO
from guestbook.modules.user.services import UserService

router = APIRouter(prefix="/users", tags=["用户模块"])


@router.post("/create", response_model=BaseResponse[UserVO], summary="创建用户")
async def create_user(payload: UserCreateDTO, db: DbSession) -> BaseResponse[UserVO]:
    """创建用户。"""
    user = await UserService(db).create_user(payload=payload)
    return BaseResponse.success(user)


@router.get("/list", response_model=BaseResponse[list[UserVO]], summary="查询用户列表")
async def list_users(db: DbSession) -> BaseResponse[list[UserVO]]:
    """查询用户列表。"""
    users = await UserService(db).list_users()
    return BaseResponse.success(users)
