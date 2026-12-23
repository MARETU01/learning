"""每道题有一个参考文档，比较前 k 条检索结果覆盖多少道题。"""

CASES = [
    # 问题、参考文档 ID、模拟检索排名
    ("怎么下载电子账单？", "A", ["A", "B"]),
    ("如何查看工单？", "B", ["A", "B"]),
    ("怎么修改通知方式？", "C", ["B", "A"]),
]


def hit_rate(cases, k):
    if not cases or k < 1:
        raise ValueError("需要非空测试集和正整数 k")
    hits = sum(expected in ranked[:k] for _, expected, ranked in cases)
    return hits / len(cases)


if __name__ == "__main__":
    for k in (1, 2):
        print(f"Hit@{k} = {hit_rate(CASES, k):.1%}")
        for question, expected, ranked in CASES:
            if expected not in ranked[:k]:
                print("  未命中", question)
