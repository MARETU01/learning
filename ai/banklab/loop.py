"""原生 Chat Completions 消息格式，区分模型轮数与实际工具次数。"""

import json

from .tools import SCHEMA, dispatch


def scripted(messages):
    """固定策略只用于演示协议和测试循环，最终金额来自真实工具返回值。"""
    if messages[-1]["role"] == "tool":
        data = json.loads(messages[-1]["content"])
        answer = data.get("error") or f"{data['month']} 合计 {data['total_fen']} 分"
        return {"role": "assistant", "content": answer}
    return {
        "role": "assistant",
        "content": None,
        "tool_calls": [
            {
                "type": "function",
                "id": "demo-1",
                "function": {"name": "expenses", "arguments": '{"month":"2026-06"}'},
            }
        ],
    }


def completion(client, model):
    def decide(messages):
        result = client.chat.completions.create(model=model, messages=messages, tools=[SCHEMA])
        choice = result.choices[0]
        if choice.finish_reason not in ("stop", "tool_calls"):
            raise RuntimeError(f"生成未正常结束：{choice.finish_reason}")
        return choice.message.model_dump(
            include={"role", "content", "tool_calls"}, exclude_none=True
        )

    return decide


def run(decide=scripted, *, user="alice", rounds=3, tool_limit=4):
    messages = [
        {"role": "system", "content": "只根据只读工具返回的支出回答，金额单位保留分。"},
        {"role": "user", "content": "2026 年 6 月总共花了多少？"},
    ]
    used = 0
    for _ in range(rounds):
        reply = decide(messages)
        messages.append(reply)
        calls = reply.get("tool_calls")
        if not calls:
            if not reply.get("content"):
                raise ValueError("模型既没有答案也没有工具请求")
            return messages
        if used + len(calls) > tool_limit:
            raise RuntimeError("超出工具调用预算")
        for call in calls:
            fn = call["function"]
            result = dispatch(fn["name"], fn["arguments"], user=user)
            # 即使参数校验失败，也用相同的 id 将错误反馈给模型。
            messages.append(
                {
                    "role": "tool",
                    "tool_call_id": call["id"],
                    "content": json.dumps(result, ensure_ascii=False),
                }
            )
            used += 1
    raise RuntimeError("模型轮数已耗尽，尚未得到最终回答")
