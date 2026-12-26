from uuid import uuid4

from banklab.tools import expenses
from banklab.trace import span


def investigate(user):
    events = []
    trace = uuid4().hex
    try:
        with span(events, trace, "report") as parent, span(events, trace, "lookup", parent):
            expenses("2026-06", user)
    except KeyError:
        pass  # 两个 span 都已经记录异常类型，演示程序继续打印记录。
    return events


if __name__ == "__main__":
    for user in ("alice", "absent"):
        for event in investigate(user):
            print(event)
