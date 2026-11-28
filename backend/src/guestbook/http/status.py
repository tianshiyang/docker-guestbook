from enum import Enum


class ResponseCode(Enum):
    """业务响应码，成员值为 (code, message)。"""

    SUCCESS = (200, "请求成功")
    FAIL = (5000, "请求失败")
    DUPLICATE = (60001, "数据已存在")
    NOT_FOUND = (60002, "数据不存在")

    @property
    def code(self) -> int:
        """获取枚举编码。"""
        return self.value[0]

    @property
    def message(self) -> str:
        """获取枚举消息。"""
        return self.value[1]
