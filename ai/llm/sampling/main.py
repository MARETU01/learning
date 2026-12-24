"""固定下一词的 logits，依次改变温度、top-k 和 top-p。"""

from collections import Counter
from math import exp
from random import Random


def distribution(logits, temperature=1.0, top_k=None, top_p=1.0):
    if not logits or temperature < 0 or not 0 < top_p <= 1 or (top_k is not None and top_k < 1):
        raise ValueError("需要非空候选、非负温度、正整数 k 和 (0,1] 内的 p")
    ranked = sorted(logits, key=logits.get, reverse=True)
    if temperature == 0:
        return {ranked[0]: 1.0}  # 本实验约定 0 表示贪心选择，避免除零

    # 本例先截断 top-k，在剩余候选上按累计概率截取 top-p，最后重新归一化。
    peak = logits[ranked[0]]
    weights = {t: exp((logits[t] - peak) / temperature) for t in ranked[:top_k]}
    target = top_p * sum(weights.values())
    selected = {}
    mass = 0
    for token, weight in weights.items():
        selected[token] = weight
        mass += weight
        if mass >= target:
            break
    return {t: w / mass for t, w in selected.items()}


if __name__ == "__main__":
    logits = {"下载": 3.0, "查看": 2.5, "打印": 1.5, "修改": 0.0}
    print("原始分数", logits)
    for params in ({}, {"temperature": 0}, {"temperature": 2}, {"top_k": 2}, {"top_p": 0.9}):
        probs = distribution(logits, **params)
        print("1) 设置", params, "→ 概率", {t: round(p, 3) for t, p in probs.items()})
        samples = Random(42).choices(list(probs), weights=list(probs.values()), k=1000)
        print("2) 固定种子抽取 1000 次", Counter(samples))
