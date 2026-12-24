"""手写一个小型稀疏向量检索器，给后面的 RAG 与评测共用。"""

from collections import Counter
from math import hypot, log

DOCUMENTS = {
    "A": "电子账单可以在账单页选择月份后下载。",
    "B": "在服务记录页输入工单编号，可以查询工单进度。",
    "C": "消息通知方式可以在个人设置页修改。",
    "D": "账单邮寄地址可以在账单页修改，下月生效。",
}


def bigrams(text):
    # 简化中文分词。相邻两个字符组成一个特征，例如“工单进度”有三个特征。
    return [text[i:i + 2] for i in range(len(text) - 1)]


def build_idf(documents):
    counts = Counter()
    for text in documents.values():
        counts.update(set(bigrams(text)))  # 同一篇里出现十次，也只算一篇
    return {term: 1 + log((1 + len(documents)) / (1 + count))
            for term, count in counts.items()}


def vector(text, idf):
    # TF 用原始出现次数。忽略词表之外的特征，避免查询时改变维度。
    weights = {term: n * idf[term] for term, n in Counter(bigrams(text)).items() if term in idf}
    norm = hypot(*weights.values())
    return {term: value / norm for term, value in weights.items()}


def search(question, *, k=2, threshold=0.15, documents=DOCUMENTS):
    if k < 1 or not 0 <= threshold <= 1:
        raise ValueError("需要正整数 k 和 [0, 1] 内的阈值")
    idf = build_idf(documents)
    query = vector(question, idf)
    ranked = []
    for source, text in documents.items():
        doc = vector(text, idf)
        # 已做 L2 归一化，点积就是余弦相似度。没有共同特征时不能召回。
        score = sum(weight * doc.get(term, 0) for term, weight in query.items())
        if score > 0 and score >= threshold:
            ranked.append((source, score, text))
    return sorted(ranked, key=lambda item: -item[1])[:k]


if __name__ == "__main__":
    idf = build_idf(DOCUMENTS)
    print("1) 比较常见词和低频词的 IDF")
    for term in ("可以", "账单", "下载"):
        print(term, round(idf[term], 3))
    for question in ("怎么下载电子账单？", "账单", "网点几点开门？"):
        print("2) 问题", question, "→ 向量", vector(question, idf))
        print("3) 检索得分")
        for source, score, text in search(question, threshold=0):
            print(f"   [{source}] {score:.3f} {text}")
