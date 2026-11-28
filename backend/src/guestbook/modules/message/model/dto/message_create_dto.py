from pydantic import BaseModel, Field


class MessageCreateDTO(BaseModel):
    """发表留言请求。"""

    user_id: int = Field(gt=0, description="留言作者的用户 ID")
    content: str = Field(min_length=1, max_length=500, description="留言内容")
