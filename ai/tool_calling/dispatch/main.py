"""把模拟模型返回的工具名和参数交给程序校验、执行。"""

import re


def dispatch(name, arguments):
    if name != "ticket_status":
        raise ValueError("未知工具")
    if not isinstance(arguments, dict) or arguments.keys() != {"ticket"}:
        raise ValueError("只接受 ticket 参数")
    ticket = arguments["ticket"]
    if not isinstance(ticket, str) or not re.fullmatch(r"T[0-9]{2}", ticket):
        raise ValueError("工单号应为 T 加两位数字")
    return {"T01": "处理中"}.get(ticket, "查无此工单")


if __name__ == "__main__":
    for name, arguments in [
        ("ticket_status", {"ticket": "T01"}),
        ("ticket_status", {"ticket": 1}),
        ("delete_ticket", {"ticket": "T01"}),
    ]:
        try:
            print(name, dispatch(name, arguments))
        except ValueError as error:
            print(name, error)
