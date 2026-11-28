from pydantic import BaseModel, ConfigDict, Field


class UserVO(BaseModel):
    """用户响应。"""

    model_config = ConfigDict(from_attributes=True)

    id: int = Field(description="用户 ID")
    username: str = Field(description="用户名")
