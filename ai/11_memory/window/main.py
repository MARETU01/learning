from collections import defaultdict, deque


class Memory:
    def __init__(self, size=2):
        self.turns = defaultdict(lambda: deque(maxlen=size))
        self.preferences = {}

    def save(self, user, thread, question, answer):
        self.turns[user, thread].append((question, answer))

    def read(self, user, thread):
        return self.preferences.get(user), list(self.turns[user, thread])


if __name__ == "__main__":
    store = Memory()
    store.preferences["alice"] = "按月汇总"
    for n in range(3):
        store.save("alice", "A", f"第 {n} 问", f"第 {n} 答")
    for user, thread in [("alice", "A"), ("alice", "B"), ("bob", "A")]:
        print(user, thread, store.read(user, thread))
