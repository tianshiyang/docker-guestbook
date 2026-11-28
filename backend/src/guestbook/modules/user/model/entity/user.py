from sqlalchemy import String
from sqlalchemy.orm import Mapped, mapped_column

from guestbook.db.base import BaseTable


class User(BaseTable):
    """表示留言板用户。"""

    __tablename__ = "users"

    username: Mapped[str] = mapped_column(String(50), unique=True)  # 用户名
