"""用工具调用协议提取字段，再由 Pydantic 验证类型、枚举和工单号。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from typing import Literal

from langchain_core.prompts import ChatPromptTemplate
from pydantic import BaseModel, ConfigDict, Field

from ai.llm_client import run_lesson


class Ticket(BaseModel):
    """用户咨询的工单信息。"""

    model_config = ConfigDict(extra="forbid")
    category: Literal["账单", "进度", "其他"]
    ticket: str | None = Field(description="没有编号时为 null", pattern=r"^T[0-9]{2}$")


def extract(model, question):
    prompt = ChatPromptTemplate.from_messages([
        ("system", "从用户原文提取类别和编号，不要编造。"),
        ("human", "{question}"),
    ])
    print("1) 字段约束", Ticket.model_json_schema()["properties"])
    # include_raw 让解析失败时仍可区分模型没有调用工具和返回字段无效。
    parser = model.with_structured_output(Ticket, method="function_calling", include_raw=True)
    result = (prompt | parser).invoke({"question": question})
    print("2) 模型建议的工具", [call["name"] for call in result["raw"].tool_calls])
    if result["parsing_error"] or result["parsed"] is None:
        print("3) 未得到合法字段，请核对输入和模型的工具调用能力。")
        return None

    ticket = result["parsed"]
    print("3) 校验通过", ticket.model_dump_json())
    print("4) 下一步", "查询工单" if ticket.ticket else "请用户补充编号")
    return ticket


if __name__ == "__main__":
    run_lesson(extract, "我想知道 T01 处理到哪一步了。")
