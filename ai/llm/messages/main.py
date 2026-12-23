"""观察多轮对话中，哪些消息会被一起提交给模型。"""

import json


def build_messages(history, question):
    return [
        {"role": "system", "content": "你是客服助手，缺少工单号时先询问。"},
        *history,
        {"role": "user", "content": question},
    ]


if __name__ == "__main__":
    history = [
        {"role": "user", "content": "我的工单号是 T01。"},
        {"role": "assistant", "content": "已收到工单号。"},
    ]
    for context in ([], history):
        print(json.dumps(build_messages(context, "进度如何？"), ensure_ascii=False, indent=2))
