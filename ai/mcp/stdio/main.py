"""客户端启动本地子进程，通过标准输入输出发现并调用一个只读工具。"""

import asyncio
import sys
from pathlib import Path

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client
from mcp.server.mcpserver import MCPServer

server = MCPServer("demo")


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
            # 先握手协商协议，再发现工具。客户端只依赖服务提供的名称和参数说明。
            info = await session.initialize()
            print("1) 协议版本", info.protocol_version)
            tools = await session.list_tools()
            for item in tools.tools:
                print("2) 发现工具", item.name, item.input_schema)
            for ticket in ("T01", "T99"):
                result = await session.call_tool("ticket_status", {"ticket": ticket})
                if result.is_error:
                    raise RuntimeError(result.content)
                print("3) 查询结果", ticket, result.content[0].text)


if __name__ == "__main__":
    if "--server" in sys.argv:
        # 服务端 stdout 留给 MCP 协议，避免混入普通 print 输出。
        server.run(transport="stdio")
    else:
        asyncio.run(main())
