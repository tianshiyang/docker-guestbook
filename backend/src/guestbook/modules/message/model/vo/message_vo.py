from pydantic import BaseModel, ConfigDict, Field


class MessageVO(BaseModel):
    """留言响应。"""

    model_config = ConfigDict(from_attributes=True)

    id: int = Field(description="留言 ID")
    user_id: int = Field(description="留言作者的用户 ID")
    username: str = Field(description="留言作者的用户名")
    content: str = Field(description="留言内容")
