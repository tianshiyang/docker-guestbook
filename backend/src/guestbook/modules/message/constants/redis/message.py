from guestbook.core.constants import REDIS_KEY_NAMESPACE

# 留言板访问计数：guestbook:message:visit-count
MESSAGE_VISIT_COUNT_KEY = f"{REDIS_KEY_NAMESPACE}:message:visit-count"
