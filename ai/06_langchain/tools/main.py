import sys

from banklab.models import online, replay
from banklab.tools import Query, expenses
from langchain.agents import create_agent
from langchain.agents.middleware import ModelCallLimitMiddleware
from langchain_core.tools import tool


@tool("expenses", args_schema=Query)
def lookup(month: str) -> dict:
    """查询演示用户指定月份的支出总额，金额单位为分。"""
    return expenses(month)


def build(live=False):
    return create_agent(
        model=online() if live else replay(),
        tools=[lookup],
        system_prompt="必须查询工具后回答，保留分作为单位。",
        middleware=[ModelCallLimitMiddleware(run_limit=3, exit_behavior="end")],
    )


if __name__ == "__main__":
    agent = build("--live" in sys.argv)
    state = agent.invoke({"messages": [{"role": "user", "content": "2026 年 6 月总共花了多少？"}]})
    for msg in state["messages"]:
        print(msg.type, getattr(msg, "tool_calls", None) or msg.content)
