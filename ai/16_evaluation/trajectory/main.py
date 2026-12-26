"""检查过程与最终答案。只检查文本会让猜中金额的回答通过。"""

import json

from banklab.loop import run


def grade(messages):
    calls = [c for m in messages if m["role"] == "assistant" for c in m.get("tool_calls", [])]
    results = [m for m in messages if m["role"] == "tool"]
    correct = False
    if len(calls) == len(results) == 1:
        call = calls[0]
        fn = call["function"]
        correct = (
            fn["name"] == "expenses"
            and json.loads(fn["arguments"]) == {"month": "2026-06"}
            and results[0]["tool_call_id"] == call["id"]
            and json.loads(results[0]["content"]).get("total_fen") == 4000
        )
    # 这是固定离线案例的精确匹配评分器，不能通用于自由文本。
    return {"正确调用": correct, "答案匹配": messages[-1].get("content") == "2026-06 合计 4000 分"}


if __name__ == "__main__":
    trace = run()
    print("正常执行", grade(trace))
    print("猜中答案", grade([trace[-1]]))
    print("重复执行", grade(trace[:-1] + trace[2:]))
