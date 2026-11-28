import os
from functools import lru_cache
from pathlib import Path
from typing import cast

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=Path(__file__).resolve().parents[3] / ".env",
        env_file_encoding="utf-8",
    )

    database_url: str = cast(str, os.environ.get("DATABASE_URL"))
    redis_url: str = cast(str, os.environ.get("REDIS_URL"))


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    return Settings()
