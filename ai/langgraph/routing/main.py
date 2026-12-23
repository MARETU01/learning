# /// script
# requires-python = ">=3.14"
# dependencies = ["langgraph>=1,<2"]
# ///
"""用条件边决定是否需要用户补全工单号。"""

from typing import TypedDict

from langgraph.graph import END, START, StateGraph


class State(TypedDict, total=False):
    ticket: str
    answer: str


def route(state: State) -> str:
    return "lookup" if state.get("ticket") else "ask"


def lookup(state: State) -> State:
    tickets = {"T01": "处理中"}
    return {"answer": tickets.get(state["ticket"], "查无此工单")}


def ask(state: State) -> State:
    return {"answer": "请提供工单号"}


def main():
    graph = StateGraph(State)
    graph.add_node("lookup", lookup)
    graph.add_node("ask", ask)
    graph.add_conditional_edges(START, route, ["lookup", "ask"])
    graph.add_edge("lookup", END)
    graph.add_edge("ask", END)
    app = graph.compile()
    for ticket in ("", "T01", "T99"):
        print(app.invoke({"ticket": ticket}))


if __name__ == "__main__":
    main()
