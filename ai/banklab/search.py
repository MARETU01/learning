"""共享语料和小型稀疏检索器。所有条款均为虚构。"""

from collections import Counter
from math import hypot, log

DOCS = {
    "D1": "电子账单每月 3 日生成，可在账单中心下载。",
    "D2": "卡片丢失时，在卡片管理中选择挂失。",
    "D3": "导出交易明细时，可以按月份筛选交易记录。",
    "D4": "账单提醒可以在通知设置里关闭。",
    "D5": "模拟账户支持修改昵称，不支持修改账号。",
}


def terms(text):
    # 中文双字词片，无需分词词典。标点和空格是边界。
    clean = "".join(c if c.isalnum() else " " for c in text.lower())
    return [s[i : i + 2] for s in clean.split() for i in range(len(s) - 1)]


class Index:
    def __init__(self, docs):
        # 文档频率统计包含该词的文档数，重复出现只计一次。
        df = Counter(t for s in docs.values() for t in set(terms(s)))
        self.idf = {t: 1 + log((1 + len(docs)) / (1 + n)) for t, n in df.items()}
        self.vectors = {key: self.encode(text) for key, text in docs.items()}

    def encode(self, text):
        counts = Counter(terms(text))
        vec = {t: n * self.idf[t] for t, n in counts.items() if t in self.idf}
        norm = hypot(*vec.values())
        return {t: v / norm for t, v in vec.items()}

    def search(self, question, k=2, threshold=0.0):
        if k < 1 or not 0 <= threshold <= 1:
            raise ValueError("k 必须为正，阈值应在 0 到 1 之间")
        q = self.encode(question)
        hits = []
        for key, vec in self.vectors.items():
            score = sum(w * vec.get(term, 0) for term, w in q.items())
            if score > 0 and score >= threshold:
                hits.append((key, score))
        return sorted(hits, key=lambda h: (-h[1], h[0]))[:k]


INDEX = Index(DOCS)


def evidence(question, k=2, threshold=0.18):
    return {key: DOCS[key] for key, _ in INDEX.search(question, k, threshold)}


def extract(question):
    matches = evidence(question, k=1)
    return next((f"[{key}] {text}" for key, text in matches.items()), "未找到依据，请补充问题。")
