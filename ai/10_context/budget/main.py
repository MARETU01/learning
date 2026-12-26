"""以字符为单位做预算。生产应用需替换成目标模型的 tokenizer 并预留输出。"""


def pack(system, turns, question, budget):
    remaining = budget - len(system) - len(question)
    if remaining < 0:
        raise ValueError("固定指令与当前问题已超限")
    selected = []
    for turn in reversed(turns):
        # 一轮可以包含多条工具消息。整体取舍，避免只留下没有调用的返回值。
        size = sum(map(len, turn))
        if size > remaining:
            break
        remaining -= size
        selected.append(turn)
    return [system, *(msg for turn in reversed(selected) for msg in turn), question]


if __name__ == "__main__":
    turns = [
        ["用户：你好", "助手：你好"],
        ["用户：查六月", "调用：查账", "返回：40元", "助手：40元"],
    ]
    for budget in (20, 38, 80):
        print(budget, pack("仅查模拟账单", turns, "上月呢？", budget))
