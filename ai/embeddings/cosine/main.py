"""用手工构造的二维向量观察方向与长度对余弦相似度的影响。"""

from math import hypot, sumprod


def cosine(a, b):
    scale = hypot(*a) * hypot(*b)
    if not scale:
        raise ValueError("零向量没有方向")
    return sumprod(a, b) / scale


if __name__ == "__main__":
    query = (1, 0)
    for vector in [(1, 0), (5, 0), (1, 1), (0, 1), (-1, 0)]:
        print(vector, round(cosine(query, vector), 3))
