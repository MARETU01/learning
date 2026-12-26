import sys

from banklab.search import evidence, extract
from pydantic import BaseModel


class Answer(BaseModel):
    source: str
    quote: str


def answer(question, live):
    if not live:
        return extract(question)
    from banklab.models import online

    docs = evidence(question)
    if not docs:
        return "未找到依据，请补充问题。"
    chain = online().with_structured_output(Answer, method="function_calling")
    reply = chain.invoke(
        [
            ("system", "根据资料回答，只给出编号和一段连续原文。没有依据时两字段均留空。"),
            ("human", f"资料 {docs}\n问题 {question}"),
        ]
    )
    # 校验原文可追溯。引用存在仍不代表它足以回答问题。
    if reply.source not in docs or not reply.quote.strip() or reply.quote not in docs[reply.source]:
        return "无法核实引用。"
    return f"[{reply.source}] {reply.quote}"


if __name__ == "__main__":
    for q in ("电子账单什么时候生成", "火星天气"):
        print(q, answer(q, "--live" in sys.argv))
