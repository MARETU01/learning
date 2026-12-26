# 09　检索、融合与引用

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 09`

看电子账单如何跨越分块边界。再读 [TF-IDF 索引](../banklab/search.py)，比较整句和双字词片。hybrid 通过 RRF 累加各路 1/(60+名次)。grounded 离线摘录首条命中，联网核验编号与连续原文。

## 建议阅读顺序

1. [chunking](chunking/main.py)　`python ai/run.py chunking`
2. [retrieval](retrieval/main.py)　`python ai/run.py retrieval`
3. [tfidf](tfidf/main.py)　`python ai/run.py tfidf`
4. [hybrid](hybrid/main.py)　`python ai/run.py hybrid`
5. [grounded](grounded/main.py)　`python ai/run.py grounded`

## 动手实验

比较“换名字”和“账单怎么关”的词片、向量与融合排名。离线向量排名为预设，联网通过 embed_documents 和 embed_query 获取向量。

## 容易忽略的细节

引用存在只证明原文可追溯。原文是否足以支持结论还需单独检查。

## 面试自测

为什么调大 K 有时提高召回率却降低回答质量？
