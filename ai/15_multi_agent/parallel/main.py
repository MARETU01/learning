"""两个角色分别只能看到自己的资料。离线用脚本回复，联网各调用一次模型。"""

import asyncio
import sys

from banklab.models import chat
from banklab.search import extract
from banklab.tools import expenses


async def brief(live):
    async def worker(role, material, offline):
        model = chat(live, offline)
        answer = await model.ainvoke(
            [
                ("system", f"你是{role}。只根据所给资料，用一句话说明，不增加推测。"),
                ("human", str(material)),
            ]
        )
        return answer.text

    # 显式拆分任务。TaskGroup 有一个任务失败时会取消另一个未完成任务。
    async with asyncio.TaskGroup() as group:
        summary = group.create_task(
            worker("账单分析员", expenses("2026-06"), "六月两笔支出，共 4000 分。")
        )
        helpdesk = group.create_task(
            worker("帮助中心专员", extract("账单下载"), "账单中心可下载电子账单。")
        )
    return {"消费概况": summary.result(), "下载方法": helpdesk.result()}


if __name__ == "__main__":
    print(asyncio.run(brief("--live" in sys.argv)))
