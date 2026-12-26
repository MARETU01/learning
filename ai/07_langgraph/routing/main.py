from typing import TypedDict

from banklab.tools import expenses
from langgraph.graph import END, START, StateGraph


class State(TypedDict, total=False):
    month: str
    answer: str


def route(state):
    return "lookup" if state.get("month") in ("2026-05", "2026-06") else "ask"


def build():
    graph = StateGraph(State)
    graph.add_node("lookup", lambda s: {"answer": str(expenses(s["month"]))})
    graph.add_node("ask", lambda s: {"answer": "请选择 2026 年 5 月或 6 月。"})
    graph.add_conditional_edges(START, route, ["lookup", "ask"])
    graph.add_edge("lookup", END)
    graph.add_edge("ask", END)
    return graph.compile()


if __name__ == "__main__":
    graph = build()
    for month in ("", "2026-06"):
        print(graph.invoke({"month": month}))
