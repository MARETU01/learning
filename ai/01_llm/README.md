# 01　从分词到生成

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 01`

观察重复字节对的合并和还原。单头注意力把 Q 与 K 的点积除以维度平方根后做 softmax，再对 V 加权求和。比较新位置能看到的前缀和生成时的采样分布。

## 建议阅读顺序

1. [tokenization](tokenization/main.py)　`python ai/run.py tokenization`
2. [attention](attention/main.py)　`python ai/run.py attention`
3. [kv_cache](kv_cache/main.py)　`python ai/run.py kv_cache`
4. [sampling](sampling/main.py)　`python ai/run.py sampling`

## 动手实验

把序列从 4 项延长至 8 项，验证 K/V 投影从 36 次降到 8 次且输出相同。固定随机种子改变温度，观察分布。

## 容易忽略的细节

示例现场学习合并规则，不能据此估算模型账单。KV 缓存仍要保存增长的前缀。

## 面试自测

有了 KV 缓存，为什么新查询仍要计算与所有可见 K 的点积？
