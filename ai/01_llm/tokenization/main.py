"""手写一次字节对合并，观察训练出来的词表如何影响长度。"""

import itertools
from collections import Counter


def merge(tokens, pair):
    result = []
    i = 0
    while i < len(tokens):
        if tuple(tokens[i : i + 2]) == pair:
            result.append(b"".join(pair))
            i += 2
        else:
            result.append(tokens[i])
            i += 1
    return result


if __name__ == "__main__":
    text = "查账 查账 查余额"
    tokens = [bytes([b]) for b in text.encode()]
    print("字符数", len(text), "UTF-8 字节数", len(tokens))
    for _ in range(8):
        counts = Counter(itertools.pairwise(tokens))
        if not counts:
            break
        pair, n = counts.most_common(1)[0]
        if n < 2:
            break
        tokens = merge(tokens, pair)
        print("合并", pair, "剩余 token", len(tokens))
    print("还原", b"".join(tokens).decode())
