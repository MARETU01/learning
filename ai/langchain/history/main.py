"""多轮对话。保留完整的问答对，观察窗口淘汰和清空历史的区别。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from collections import deque

from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder

from ai.llm_client import run_lesson

PROMPT = ChatPromptTemplate.from_messages([
    ("system", "只根据本次对话回答。缺少工单号时询问用户，不能猜测。"),
    MessagesPlaceholder("history"),
    ("human", "{question}"),
])


def turn(model, history, question):
    previous = [message for pair in history for message in pair]
    messages = PROMPT.format_messages(history=previous, question=question)
    print(f"发送 {len(messages)} 条消息，其中历史 {len(previous)} 条")
    reply = model.invoke(messages)
    # 只在成功返回后更新窗口，避免下一次请求夹带没有回答的问题。
    history.append((messages[-1], reply))
    return reply.text


def dialogue(model, question):
    history = deque(maxlen=2)
    print("每个问题调用一次模型。/clear 清空记忆，/exit 或空行退出。")
    while question and question != "/exit":
        if question == "/clear":
            history.clear()
            print("历史已清空")
        else:
            print("你 →", question)
            print("模型 →", turn(model, history, question))
        try:
            question = input("下一条 > ").strip()
        except EOFError:
            break


if __name__ == "__main__":
    run_lesson(dialogue, "请记住我的工单编号是 T01。")
