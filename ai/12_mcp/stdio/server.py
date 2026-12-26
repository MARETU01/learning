"""子进程的 stdout 专供协议使用。调试信息请写入 stderr。"""

import json

from banklab.tools import dispatch
from mcp.server import MCPServer

server = MCPServer("demo-bank")


@server.tool()
def monthly_total(month: str) -> dict[str, int | str]:
    """查询演示账户月度支出，仅支持 2026-05 与 2026-06。"""
    return dispatch("expenses", json.dumps({"month": month}), user="alice")


if __name__ == "__main__":
    server.run(transport="stdio")
