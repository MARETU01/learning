from banklab.search import INDEX

CASES = [
    ("下载电子账单", {"D1"}),
    ("丢失卡片", {"D2"}),
    ("账单", {"D1", "D4"}),
    ("换名字", {"D5"}),  # 有语义关联，但与“修改昵称”没有共同的双字词片。
]


def evaluate(k):
    hits = recalls = 0
    for query, gold in CASES:
        found = {key for key, _ in INDEX.search(query, k)}
        correct = gold & found
        hits += bool(correct)
        recalls += len(correct) / len(gold)
    return {"Hit@K": hits / len(CASES), "平均 Recall@K": recalls / len(CASES)}


if __name__ == "__main__":
    for k in (1, 2):
        print(k, evaluate(k))
