"""完整走一遍工具协议。模型提议，本地校验执行，再把结果传回模型。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from langchain_core.messages import HumanMessage, SystemMessage, ToolMessage
from langchain_core.tools import tool

from ai.llm_client import run_lesson
from ai.tool_calling.dispatch.main import dispatch


@tool
def ticket_status(ticket: str) -> str:
    """查询工单的当前进度。ticket 必须是 T 加两位数字，例如 T01。"""
    return dispatch("ticket_status", {"ticket": ticket})


def lookup(model, question):
    messages = [
        SystemMessage(content="有工单号时调用查询工具，缺少时询问用户。不得编造进度。"),
        HumanMessage(content=question),
    ]
    print("1) 注册只读工具", ticket_status.name)
    # bind_tools 发送工具说明，并不会执行函数。
    proposal = model.bind_tools([ticket_status]).invoke(messages)
    if proposal.invalid_tool_calls:
        print("工具参数无法解析，停止执行")
        return None
    if not proposal.tool_calls:
        print("2) 模型没有请求工具", proposal.text)
        return proposal.text

    calls = proposal.tool_calls
    ids = [call.get("id") for call in calls]
    if len(calls) > 3 or not all(ids) or len(set(ids)) != len(ids):
        print("工具数量超限或调用编号异常，停止执行")
        return None

    messages.append(proposal)
    for call in calls:
        # 只接受本地白名单，模型提供的任意函数名都不能直接执行。
        args = call["args"]
        if call["name"] != ticket_status.name or args.keys() != {"ticket"}:
            result = "工具名或参数不合法"
        else:
            try:
                result = ticket_status.invoke(args)
            except ValueError:
                result = "工单编号格式错误，请用户核对"
        print(f"2) {call['id']} → {result}")
        messages.append(ToolMessage(content=result, tool_call_id=call["id"]))

    # 最后一次用未绑定工具的模型收尾，最多两次网络请求。
    answer = model.invoke(messages)
    print("3) 最终回答", answer.text)
    return answer.text


if __name__ == "__main__":
    run_lesson(lookup, "请查一下工单 T01 的进度。")
