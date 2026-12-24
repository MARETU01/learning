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


def build_graph():
    graph = StateGraph(State)
    graph.add_node("lookup", lookup)
    graph.add_node("ask", ask)
    graph.add_conditional_edges(START, route, ["lookup", "ask"])
    graph.add_edge("lookup", END)
    graph.add_edge("ask", END)
    return graph.compile()


def main():
    app = build_graph()
    for ticket in ("", "T01", "T99"):
        print("1) 输入工单号", repr(ticket))
        # updates 只输出每个节点的增量。合并前后比较，ticket 仍然保留在状态中。
        state = {"ticket": ticket}
        for update in app.stream(state, stream_mode="updates"):
            for name, changes in update.items():
                print("2) 执行节点", name, "→", changes)
                state.update(changes)
        print("3) 合并后", state)


if __name__ == "__main__":
    main()
