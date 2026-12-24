"""手算单头缩放点积注意力。固定第二个位置，比较能和不能看未来时的输出。"""

from math import exp, sqrt, sumprod


def attend(query, keys, values, *, position, causal):
    if not 0 <= position < len(keys) or len(keys) != len(values):
        raise ValueError("位置越界或 K/V 行数不一致")
    scores = [sumprod(query, key) / sqrt(len(query)) for key in keys]
    if causal:
        # 先屏蔽，再归一化。exp(-∞) = 0，未来位置不再分走概率。
        scores[position + 1:] = [-float("inf")] * (len(keys) - position - 1)
    peak = max(scores)
    weights = [exp(score - peak) for score in scores]
    total = sum(weights)
    weights = [w / total for w in weights]
    # 权重由 Q、K 决定。每个输出维度取所有 V 在该维度上的加权和。
    output = [sumprod(weights, column) for column in zip(*values, strict=True)]
    return scores, weights, output


if __name__ == "__main__":
    query = [1, 0]
    keys = [[1, 0], [0, 1], [4, 0]]
    values = [[1, 0], [0, 1], [10, 10]]
    for causal in (False, True):
        print("=== 因果掩码", causal, "===")
        result = attend(query, keys, values, position=1, causal=causal)
        for label, numbers in zip(("1) 分数", "2) 权重", "3) 输出"), result):
            print(label, [round(x, 3) for x in numbers])
