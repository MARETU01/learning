"""用手工构造的二维向量观察方向与长度对余弦相似度的影响。"""

from math import hypot, sumprod


def cosine(a, b):
    scale = hypot(*a) * hypot(*b)
    if not scale:
        raise ValueError("零向量没有方向")
    return sumprod(a, b) / scale


if __name__ == "__main__":
    query = (1, 0)
    print("1) 固定查询", query)
    print("2) 比较点积与余弦")
    for vector in [(1, 0), (5, 0), (1, 1), (0, 1), (-1, 0)]:
        print(vector, "点积", sumprod(query, vector), "余弦", round(cosine(query, vector), 3))
    try:
        cosine(query, (0, 0))
    except ValueError as error:
        print("3) 零向量的边界情况", error)
