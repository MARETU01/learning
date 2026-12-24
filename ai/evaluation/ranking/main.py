"""用同一套真实检索结果比较 Hit@k 与 MRR，检查阈值和排序的影响。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from statistics import mean

from ai.rag.tfidf.main import search

CASES = [
    ("电子账单怎么下载？", "A"),
    ("查询工单进度", "B"),
    ("如何修改通知方式？", "C"),
    ("如何修改账单地址？", "D"),
    ("电子账单地址怎么改？", "D"),  # “电子账单”让 A 排在 D 前
    ("我的报修到哪一步了？", "B"),  # 缺少共同词，增加 k 也无济于事
]


def evaluate(cases, threshold):
    ranks = []
    for question, target in cases:
        ids = [source for source, _, _ in search(question, k=4, threshold=threshold)]
        rank = ids.index(target) + 1 if target in ids else None
        print(f"   {question} → {ids}，目标 {target}，名次 {rank or '未召回'}")
        ranks.append(rank)
    return {
        "Hit@1": mean(rank == 1 for rank in ranks),
        "Hit@2": mean(rank in (1, 2) for rank in ranks),
        # 每道题只标一个相关文档。排第 2 贡献 1/2，未召回贡献 0。
        "MRR": mean(1 / rank if rank else 0 for rank in ranks),
    }


if __name__ == "__main__":
    for threshold in (0.15, 0.45):
        print("=== 最低相似度", threshold, "===")
        for name, value in evaluate(CASES, threshold).items():
            print(f"{name} = {value:.3f}")
