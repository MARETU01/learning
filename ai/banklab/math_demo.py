from math import exp, hypot, sqrt, sumprod


def cosine(a, b):
    norm = hypot(*a) * hypot(*b)
    if not norm:
        raise ValueError("零向量没有方向")
    return sumprod(a, b) / norm


def softmax(scores):
    # 同减最大值，防止 exp(1000) 溢出。
    high = max(scores)
    weights = [exp(x - high) for x in scores]
    total = sum(weights)
    return [w / total for w in weights]


def attend(query, keys, values):
    """单头、单位置。只传入当前位置可见的前缀，就相当于加了因果掩码。"""
    weights = softmax([sumprod(query, k) / sqrt(len(query)) for k in keys])
    return weights, [sumprod(weights, col) for col in zip(*values, strict=True)]
