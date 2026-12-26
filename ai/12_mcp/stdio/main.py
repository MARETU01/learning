import asyncio
import sys
from pathlib import Path

from mcp import ClientSession, StdioServerParameters, stdio_client


async def query(month):
    here = Path(__file__).resolve()
    params = StdioServerParameters(
        command=sys.executable,
        args=[str(here.with_name("server.py"))],
        env={"PYTHONPATH": str(here.parents[2]), "PYTHONUTF8": "1"},
    )
    async with (
        asyncio.timeout(20),
        stdio_client(params) as (reader, writer),
        ClientSession(reader, writer) as client,
    ):
        await client.initialize()
        tools = await client.list_tools()
        names = [item.name for item in tools.tools]
        if "monthly_total" not in names:
            raise LookupError(names)
        result = await client.call_tool("monthly_total", {"month": month})
        if result.is_error or result.structured_content is None:
            raise RuntimeError(result.content)
        return names, result.structured_content


if __name__ == "__main__":
    print(asyncio.run(query("2026-06")))
