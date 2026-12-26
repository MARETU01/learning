"""无答案样本单独计算误答倾向，避免把所有拒答计为检索失败。"""

from banklab.search import INDEX

CASES = [
    ("电子账单下载", "D1"),
    ("挂失", "D2"),
    ("筛选交易明细", "D3"),
    ("账单怎么关", "D4"),
    ("修改昵称", "D5"),
    ("换名字", "D5"),
    ("火星天气", None),
    ("修改贷款利率", None),
]


def evaluate(k, threshold):
    ranks, negatives = [], []
    for question, gold in CASES:
        ids = [key for key, _ in INDEX.search(question, k, threshold)]
        if gold is None:
            negatives.append(bool(ids))
        else:
            ranks.append(ids.index(gold) + 1 if gold in ids else 0)
    return {
        "Hit@K": sum(bool(r) for r in ranks) / len(ranks),
        "MRR@K": sum(1 / r for r in ranks if r) / len(ranks),
        "无答案误召回率": sum(negatives) / len(negatives),
    }


if __name__ == "__main__":
    for k in (1, 2):
        for floor in (0, 0.3, 0.6):
            print(k, floor, {key: round(v, 3) for key, v in evaluate(k, floor).items()})
