from contextlib import contextmanager
from time import perf_counter
from uuid import uuid4


@contextmanager
def span(events, trace_id, name, parent=None):
    # 白名单记录，不保存提示词、异常正文、用户信息或凭据。
    event = {"trace_id": trace_id, "span_id": uuid4().hex, "parent": parent, "name": name}
    start = perf_counter()
    try:
        yield event["span_id"]
        event["status"] = "ok"
    except BaseException as exc:
        event["status"] = type(exc).__name__
        raise
    finally:
        event["ms"] = round((perf_counter() - start) * 1000, 3)
        events.append(event)
