# /// script
# requires-python = ">=3.14"
# dependencies = ["mcp>=1.12,<2"]
# ///
"""客户端启动本地子进程，通过标准输入输出发现并调用一个只读工具。"""

import asyncio
import sys
from pathlib import Path

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from mcp.server.fastmcp import FastMCP

server = FastMCP("demo")


@server.tool()
def ticket_status(ticket: str) -> str:
    """查询模拟工单进度。"""
    return {"T01": "处理中"}.get(ticket, "查无此工单")


async def main():
    params = StdioServerParameters(
        command=sys.executable, args=[str(Path(__file__).resolve()), "--server"]
    )
    async with stdio_client(params) as (reader, writer):
        async with ClientSession(reader, writer) as session:
            await session.initialize()
            tools = await session.list_tools()
            print("发现工具", [tool.name for tool in tools.tools])
            result = await session.call_tool("ticket_status", {"ticket": "T01"})
            if result.isError:
                raise RuntimeError(result.content)
            print("查询结果", result.content[0].text)


if __name__ == "__main__":
    if "--server" in sys.argv:
        # 服务端 stdout 留给 MCP 协议，避免混入普通 print 输出。
        server.run(transport="stdio")
    else:
        asyncio.run(main())
