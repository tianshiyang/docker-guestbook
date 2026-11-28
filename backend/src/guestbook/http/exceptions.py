from http import HTTPStatus

from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException as StarletteHTTPException
from starlette.requests import Request
from starlette.responses import JSONResponse

from guestbook.http.response import BaseResponse
from guestbook.http.status import ResponseCode


class BizException(Exception):
    """业务异常，message 会直接透出给前端展示。"""

    def __init__(self, message: str, *, code: ResponseCode = ResponseCode.FAIL) -> None:
        super().__init__(message)
        self.message = message
        self.code = code


def register_exception_handlers(app: FastAPI) -> None:
    """注册全局异常处理器，所有异常统一返回 HTTP 200 + 标准响应体。"""

    @app.exception_handler(BizException)
    async def biz_exception_handler(request: Request, exc: BizException) -> JSONResponse:
        """业务报错。"""

        response: BaseResponse[None] = BaseResponse.fail(message=exc.message, code=exc.code.code)
        return JSONResponse(status_code=HTTPStatus.OK, content=response.model_dump(mode="json"))

    @app.exception_handler(StarletteHTTPException)
    async def http_exception_handler(request: Request, exc: StarletteHTTPException) -> JSONResponse:
        """404、405 这类框架异常，统一按通用失败处理。"""
        response: BaseResponse[None] = BaseResponse.fail(message=str(exc.detail))
        return JSONResponse(status_code=HTTPStatus.OK, content=response.model_dump(mode="json"))

    @app.exception_handler(RequestValidationError)
    async def validation_exception_handler(
        request: Request, exc: RequestValidationError
    ) -> JSONResponse:
        """取第一条参数校验错误拼成可直接展示的提示文案。"""
        error = exc.errors()[0] if exc.errors() else {}
        location = ".".join(str(part) for part in error.get("loc", ()) if part != "body")
        detail = str(error.get("msg", "") or "请求参数错误")
        message = f"{location}: {detail}" if location else detail
        response: BaseResponse[None] = BaseResponse.fail(message=message)
        return JSONResponse(status_code=HTTPStatus.OK, content=response.model_dump(mode="json"))
