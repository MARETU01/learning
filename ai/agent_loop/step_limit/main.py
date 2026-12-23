"""用确定性函数模拟模型决策，观察正常结束和重复调用两条路径。"""


def decide(observation, repeat):
    if observation is None or repeat:
        return "ticket_status", "T01"
    return "finish", f"工单状态为{observation}"


def run(*, repeat=False, max_steps=3):
    observation = None
    for step in range(1, max_steps + 1):
        action, value = decide(observation, repeat)
        print(f"第 {step} 步", action, value)
        if action == "finish":
            return value
        if action != "ticket_status":
            raise ValueError("未知动作")
        observation = {"T01": "处理中"}.get(value, "查无此工单")
    raise RuntimeError("达到步数上限")


if __name__ == "__main__":
    print(run())
    try:
        run(repeat=True)
    except RuntimeError as error:
        print(error)
