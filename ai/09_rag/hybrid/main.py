"""RRF 只使用名次，无需让向量相似度和词频分数处于相同尺度。"""

import sys
from collections import Counter

from banklab.config import settings
from banklab.math_demo import cosine
from banklab.search import DOCS, INDEX


def fuse(*rankings, offset=60):
    scores = Counter()
    for ranking in rankings:
        for rank, key in enumerate(ranking, start=1):
            scores[key] += 1 / (offset + rank)
    return scores.most_common()


def experiment(live):
    if live:
        from langchain_openai import OpenAIEmbeddings

        name, options = settings("OPENAI_EMBEDDING_MODEL")
        model = OpenAIEmbeddings(model=name, check_embedding_ctx_length=False, **options)
        vectors = model.embed_documents(list(DOCS.values()))
    # 离线只回放两组假设的向量排名，用来单独观察融合逻辑。
    for question, fixture in [("换名字", ["D5", "D2"]), ("账单怎么关", ["D4", "D3"])]:
        sparse = [key for key, _ in INDEX.search(question)]
        if live:
            query = model.embed_query(question)
            scores = {key: cosine(query, v) for key, v in zip(DOCS, vectors, strict=True)}
            dense = sorted(scores, key=scores.get, reverse=True)[:2]
        else:
            dense = fixture
        print(
            question,
            "稀疏",
            sparse,
            "向量" if live else "模拟向量",
            dense,
            "融合",
            fuse(sparse, dense),
        )


if __name__ == "__main__":
    experiment("--live" in sys.argv)
