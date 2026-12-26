import sys

from banklab.models import chat
from langchain_core.messages import HumanMessage

if __name__ == "__main__":
    model = chat("--live" in sys.argv, "好的。", "你想按类别分组。")
    history = []
    for question in ("请按类别分组账单。", "刚才我想怎么分组？"):
        history.append(HumanMessage(question))
        # 显式回传历史。第 11 章再处理长对话和跨会话偏好。
        answer = model.invoke(history)
        history.append(answer)
        print([m.type for m in history], answer.content)
