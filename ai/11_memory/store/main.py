"""用 LangGraph Store 的 namespace 区分用户和记忆类型。"""

from langgraph.store.memory import InMemoryStore

if __name__ == "__main__":
    store = InMemoryStore()
    key = ("alice", "preferences")
    store.put(key, "currency", {"value": "CNY"})
    print(store.get(key, "currency").value)
    print("另一位用户", store.get(("bob", "preferences"), "currency"))
    store.delete(key, "currency")
    print("删除后", store.get(key, "currency"))
