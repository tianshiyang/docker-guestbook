"""公共 VO 基类。"""

from pydantic import BaseModel, ConfigDict


class BaseVO(BaseModel):
    """业务表通用响应基类，供详情、列表 VO 继承。"""

    model_config = ConfigDict(from_attributes=True)
