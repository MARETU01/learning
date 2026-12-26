from pathlib import Path
from tempfile import TemporaryDirectory
from typing import TypedDict

from langgraph.checkpoint.sqlite import SqliteSaver
from langgraph.graph import END, START, StateGraph
from langgraph.types import Command, interrupt


class Report(TypedDict, total=False):
    month: str
    approved: bool
    result: str


def review(state):
    # 恢复时会从节点开头重跑。这里不做写入或发送动作。
    decision = interrupt({"预览": state["month"], "操作": "生成本地模拟报表"})
    return {"approved": decision is True}


def build(saver):
    graph = StateGraph(Report)
    graph.add_node("review", review)
    graph.add_node("finish", lambda s: {"result": "已生成模拟报表" if s["approved"] else "已取消"})
    graph.add_edge(START, "review")
    graph.add_edge("review", "finish")
    graph.add_edge("finish", END)
    return graph.compile(checkpointer=saver)


def demo(path, decision):
    config = {"configurable": {"thread_id": "report-1"}}
    with SqliteSaver.from_conn_string(str(path)) as saver:
        paused = build(saver).invoke({"month": "2026-06"}, config)
        preview = paused["__interrupt__"][0].value
    # 主动关闭连接并重新构建图，验证恢复依赖持久化状态。
    with SqliteSaver.from_conn_string(str(path)) as saver:
        state = build(saver).invoke(Command(resume=decision), config)
        return preview, state["result"]


if __name__ == "__main__":
    with TemporaryDirectory() as folder:
        for decision in (True, False):
            print(demo(Path(folder) / f"{decision}.db", decision))
