"""让图暂停等待人工确认，再用同一 thread_id 恢复。所有操作均在内存中。"""

from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph
from langgraph.types import Command, interrupt


class State(TypedDict, total=False):
    draft: str
    approved: bool
    status: str


def review(state: State):
    # 恢复时这个节点会从头执行。把有副作用的步骤放到后面的独立节点。
    approved = interrupt({"请确认工单内容": state["draft"]})
    return {"approved": approved is True}


def build_graph():
    graph = StateGraph(State)
    graph.add_node("review", review)
    graph.add_node("submit", lambda state: {"status": "已模拟提交"})
    graph.add_node("cancel", lambda state: {"status": "已取消"})
    graph.add_edge(START, "review")
    graph.add_conditional_edges("review", lambda state: "submit" if state["approved"] else "cancel",
                                ["submit", "cancel"])
    graph.add_edge("submit", END)
    graph.add_edge("cancel", END)
    return graph.compile(checkpointer=InMemorySaver())


if __name__ == "__main__":
    app = build_graph()
    for thread, approved in [("A", False), ("B", True)]:
        config = {"configurable": {"thread_id": thread}}
        result = app.invoke({"draft": "复核账单 T01"}, config)
        print("1) 线程", thread, "暂停", result["__interrupt__"][0].value)
        print("2) 待恢复的节点", app.get_state(config).next)
        resumed = app.invoke(Command(resume=approved), config)
        print("3) 回复", approved, "→", resumed["status"])
