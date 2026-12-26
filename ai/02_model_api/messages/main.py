"""从原生 SDK 的 messages 和 usage 开始，和第 06 章对照。"""

import sys
from time import perf_counter


def request(messages, live):
    if not live:
        return "之前指定的币种是人民币。", "离线固定响应，无计费数据"
    from banklab.config import settings
    from openai import OpenAI

    model, options = settings()
    with OpenAI(**options) as client:
        result = client.chat.completions.create(model=model, messages=messages)
        return result.choices[0].message.content, result.usage


if __name__ == "__main__":
    messages = [
        {"role": "system", "content": "仅根据对话记录回答，不知道就说不知道。"},
        {"role": "user", "content": "报表用人民币。"},
        {"role": "assistant", "content": "已记录。"},
        {"role": "user", "content": "刚才指定了哪种币种？"},
    ]
    start = perf_counter()
    print(messages)
    print(*request(messages, "--live" in sys.argv))
    print(f"总耗时 {perf_counter() - start:.3f}s")
