import sys
from time import perf_counter

from banklab.models import chat

if __name__ == "__main__":
    model = chat("--live" in sys.argv, "本月交通支出共四元。")
    start = perf_counter()
    first = None
    for chunk in model.stream("把‘交通支出400分’改写成以元为单位的一句话。"):
        if chunk.text:
            # 空的角色块不计入首段文本延迟。一个 chunk 可能包含多个 token。
            if first is None:
                first = perf_counter() - start
            print(chunk.text, end="", flush=True)
    print(f"\n首段文本 {first}s，总耗时 {perf_counter() - start:.3f}s")
