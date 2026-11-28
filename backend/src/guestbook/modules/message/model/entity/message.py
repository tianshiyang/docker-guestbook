from sqlalchemy import ForeignKey, Text
from sqlalchemy.orm import Mapped, mapped_column

from guestbook.db.base import BaseTable


class Message(BaseTable):
    """表示一条留言。"""

    __tablename__ = "messages"

    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"))  # 留言作者
    content: Mapped[str] = mapped_column(Text)  # 留言内容
