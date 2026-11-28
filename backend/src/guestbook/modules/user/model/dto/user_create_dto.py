from pydantic import BaseModel, Field


class UserCreateDTO(BaseModel):
    """创建用户请求。"""

    username: str = Field(min_length=1, max_length=50, description="用户名")
