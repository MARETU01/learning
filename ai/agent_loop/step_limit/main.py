"""用确定性函数模拟模型决策，观察正常结束和重复调用两条路径。"""


def decide(observation, repeat):
    if observation is None or repeat:
        return "ticket_status", "T01"
    return "finish", f"工单状态为{observation}"


def run(*, repeat=False, max_steps=3):
    # 一步对应一次决策。模型即使拿到了最后一步的观察，也需要下一步才能回答。
    observation = None
    for step in range(1, max_steps + 1):
        action, value = decide(observation, repeat)
        print(f"第 {step} 步", action, value)
        if action == "finish":
            return value
        if action != "ticket_status":
            raise ValueError("未知动作")
        observation = {"T01": "处理中"}.get(value, "查无此工单")
        print("  工具返回 →", observation)
    raise RuntimeError("达到步数上限")


if __name__ == "__main__":
    print("1) 先查工单，再根据观察结束")
    print(run())
    print("2) 忽略工具结果，每次都提出相同请求")
    try:
        run(repeat=True)
    except RuntimeError as error:
        print(error)
