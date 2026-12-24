"""用同一条链比较一次返回和分块返回。每次运行只发一个请求。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from time import perf_counter

from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate

from ai.llm_client import run_lesson


def explain(model, question, *, streaming=True):
    prompt = ChatPromptTemplate.from_messages([
        ("system", "用一个小例子讲解概念，最后出一道自测题。"),
        ("human", "{question}"),
    ])
    # ChatPromptValue → AIMessage → str。| 只组装步骤，迭代时才执行流式请求。
    chain = prompt | model | StrOutputParser()
    inputs = {"question": question}
    print("1) 模板变量", prompt.input_variables)
    print("2) 模型输出")
    start = perf_counter()
    parts = []
    chunks = chain.stream(inputs) if streaming else [chain.invoke(inputs)]
    for chunk in chunks:
        if not chunk:  # 有些块只承载元数据
            continue
        if not parts:
            first = perf_counter() - start
        print(chunk, end="", flush=True)
        parts.append(chunk)

    print(f"\n3) 共 {len(parts)} 个非空文本块，耗时 {perf_counter() - start:.2f} 秒")
    if parts:
        print(f"   首段文本等待 {first:.2f} 秒。块数不等于 token 数。")
    return "".join(parts)


if __name__ == "__main__":
    run_lesson(explain, "什么是生成器？")
