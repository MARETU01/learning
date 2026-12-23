"""按会话分别保留最近两轮完整问答。"""

from collections import defaultdict, deque


if __name__ == "__main__":
    sessions = defaultdict(lambda: deque(maxlen=2))
    for session, question, answer in [
        ("A", "查询工单", "请提供工单号"),
        ("B", "怎么下载账单？", "请前往账单页"),
        ("A", "T01", "处理中"),
        ("A", "去哪里看？", "请查看服务记录"),
    ]:
        sessions[session].append((question, answer))
        print(session, list(sessions[session]))
