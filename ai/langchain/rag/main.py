"""检索 → 拼接带编号的证据 → 调用模型 → 检查引用是否来自候选集。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

import re

from langchain_core.prompts import ChatPromptTemplate

from ai.llm_client import run_lesson
from ai.rag.tfidf.main import search

PROMPT = ChatPromptTemplate.from_messages([
    ("system", "只依据给出的资料回答，句末标注来源，如 [A]。资料不充分就回答资料不足。"),
    ("human", "资料\n{context}\n\n问题\n{question}"),
])


def answer(model, question):
    hits = search(question)
    print("1) 候选文档", [(source, round(score, 3)) for source, score, _ in hits])
    if not hits:
        print("资料不足，跳过模型请求。")
        return None

    context = "\n".join(f"[{source}] {text}" for source, _, text in hits)
    print("2) 放入提示词的资料\n" + context)
    reply = (PROMPT | model).invoke({"context": context, "question": question})
    print("3) 模型原文", reply.text)

    # 编号存在只说明引用来自候选集，结论是否有证据仍需逐句核对。
    cited = set(re.findall(r"\[([^\[\]]+)\]", reply.text))
    available = {source for source, _, _ in hits}
    if not cited or not cited <= available:
        print("4) 缺少引用或引用越界，请人工核实。")
        return None
    print("4) 引用编号均在候选集内")
    return reply.text


if __name__ == "__main__":
    run_lesson(answer, "怎么下载电子账单？")
