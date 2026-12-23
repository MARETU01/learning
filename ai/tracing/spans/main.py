"""用同一个 trace_id 关联两个步骤，记录各自耗时与异常类型。"""

import json
from contextlib import contextmanager
from time import perf_counter_ns
from uuid import uuid4


@contextmanager
def span(trace_id, name):
    event = {"trace_id": trace_id, "name": name, "status": "ok"}
    start = perf_counter_ns()
    try:
        yield
    except Exception as error:
        event["status"] = type(error).__name__
        raise
    finally:
        event["duration_us"] = (perf_counter_ns() - start) / 1000
        print(json.dumps(event))


if __name__ == "__main__":
    trace_id = uuid4().hex
    with span(trace_id, "parse"):
        ticket = "T01".lower()
    try:
        with span(trace_id, "lookup"):
            print({"T01": "处理中"}[ticket])
    except KeyError:
        print("工单未找到，请检查编号格式")
