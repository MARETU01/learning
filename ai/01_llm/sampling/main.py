from collections import Counter
from random import Random

from banklab.math_demo import softmax


def distribution(logits, temperature, top_k, top_p):
    if temperature <= 0 or top_k < 1 or not 0 < top_p <= 1:
        raise ValueError("检查温度、候选数与累计概率")
    words = sorted(logits, key=logits.get, reverse=True)[:top_k]
    probs = softmax([logits[w] / temperature for w in words])
    # 本例先做 top-k，再在重归一化的分布上做 nucleus sampling。
    keep = 1
    while keep < len(words) and sum(probs[:keep]) < top_p:
        keep += 1
    return {w: p / sum(probs[:keep]) for w, p in zip(words[:keep], probs)}


if __name__ == "__main__":
    for temp in (0.3, 1, 2):
        dist = distribution({"余额": 4, "账单": 3, "挂失": 2, "天气": 0}, temp, 3, 0.9)
        draws = Random(42).choices(list(dist), list(dist.values()), k=1000)
        print("温度", temp, "候选", list(dist), Counter(draws))
