"""一次请求经过哪些对象？从消息列表到 AIMessage，再查看用量。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from langchain_core.messages import HumanMessage, SystemMessage

from ai.llm_client import run_lesson


def chat(model, question):
    messages = [
        SystemMessage(content="你是 Python 老师。用一个例子解释问题，限三句话。"),
        HumanMessage(content=question),
    ]
    print("1) 发送给模型的消息")
    for message in messages:
        print(f"   {message.type} → {message.text}")

    # 真正的网络请求发生在 invoke。保留完整消息才能读取用量和工具调用。
    reply = model.invoke(messages)
    print("2) 收到", type(reply).__name__)
    print(reply.text or "（没有文本，请检查模型的返回格式）")
    print("3) 停止原因", reply.response_metadata.get("finish_reason", "未返回"))
    print("   Token 用量", reply.usage_metadata or "服务未提供")
    return reply


if __name__ == "__main__":
    run_lesson(chat, "迭代器和列表有什么区别？")
