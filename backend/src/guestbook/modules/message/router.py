"""留言接口。"""

from fastapi import APIRouter

from guestbook.common.dependencies import DbSession
from guestbook.http import BaseResponse
from guestbook.modules.message.model.dto import MessageCreateDTO
from guestbook.modules.message.model.vo import MessageVO
from guestbook.modules.message.services import MessageService

router = APIRouter(prefix="/messages", tags=["留言模块"])


@router.post("/create", response_model=BaseResponse[MessageVO], summary="发表留言")
async def create_message(payload: MessageCreateDTO, db: DbSession) -> BaseResponse[MessageVO]:
    """发表留言。"""
    message = await MessageService(db).create_message(payload=payload)
    return BaseResponse.success(message)


@router.get("/list", response_model=BaseResponse[list[MessageVO]], summary="查询留言列表")
async def list_messages(db: DbSession) -> BaseResponse[list[MessageVO]]:
    """查询留言列表。"""
    messages = await MessageService(db).list_messages()
    return BaseResponse.success(messages)


@router.get("/visit-count", response_model=BaseResponse[int], summary="查询留言列表访问次数")
async def get_visit_count(db: DbSession) -> BaseResponse[int]:
    """查询留言列表访问次数。"""
    count = await MessageService(db).get_visit_count()
    return BaseResponse.success(count)
