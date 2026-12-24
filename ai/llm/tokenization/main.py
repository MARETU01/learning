"""用三个训练词手算 BPE。先学合并规则，再把同一套规则用于新词。"""

from collections import Counter


def merge(tokens, pair):
    # 从左向右合并，不能重叠。例如 aaa 合并 aa 一次后剩下 [aa, a]。
    result = []
    i = 0
    while i < len(tokens):
        if tuple(tokens[i:i + 2]) == pair:
            result.append("".join(pair))
            i += 2
        else:
            result.append(tokens[i])
            i += 1
    return result


def train(words, steps):
    corpus = [list(word) for word in words]
    rules = []
    for _ in range(steps):
        counts = Counter(pair for word in corpus for pair in zip(word, word[1:]))
        if not counts:
            break
        # 频次相同时采用首次遇到的字符对，方便逐步复现。
        pair, count = counts.most_common(1)[0]
        corpus = [merge(word, pair) for word in corpus]
        rules.append(pair)
        print(f"第 {len(rules)} 轮 {pair} 出现 {count} 次 → {corpus}")
    return rules


def encode(word, rules):
    tokens = list(word)
    for pair in rules:
        tokens = merge(tokens, pair)
    return tokens


if __name__ == "__main__":
    print("1) 在小语料上学习规则")
    rules = train(["账单", "电子账单", "账单下载"], steps=3)
    print("2) 对新词复用规则")
    for text in ("电子账单下载", "纸质账单"):
        tokens = encode(text, rules)
        print(text, "→", tokens, "字符数", len(text), "词元数", len(tokens))
    print("本例从字符开始，省略字节编码和特殊词元，不能用来估算服务费用。")
