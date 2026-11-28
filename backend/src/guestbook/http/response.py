from pydantic import BaseModel, Field

from guestbook.http.status import ResponseCode


class BaseResponse[T](BaseModel):
    """统一响应体，路由直接返回本模型即可。"""

    code: int = Field(default=ResponseCode.SUCCESS.code, description="业务响应码")
    message: str = Field(default=ResponseCode.SUCCESS.message, description="提示信息")
    data: T | None = Field(default=None, description="响应数据")

    @classmethod
    def success(
        cls,
        data: T | None = None,
        message: str = ResponseCode.SUCCESS.message,
    ) -> BaseResponse[T]:
        """构造成功响应。"""
        return cls(data=data, message=message)

    @classmethod
    def fail(
        cls,
        data: T | None = None,
        message: str = ResponseCode.FAIL.message,
        code: int = ResponseCode.FAIL.code,
    ) -> BaseResponse[T]:
        """构造失败响应。"""
        return cls(data=data, message=message, code=code)
