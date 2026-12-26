# 16　检索排名与任务验收

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 16`

Hit 统计是否命中任一相关文档，Recall 看相关文档找回比例，MRR 对首个正确排名的倒数取平均。无答案误召回率单独计算。轨迹评测再检查工具选择、参数、次数与结果。

## 建议阅读顺序

1. [hit_rate](hit_rate/main.py)　`python ai/run.py hit_rate`
2. [ranking](ranking/main.py)　`python ai/run.py ranking`
3. [trajectory](trajectory/main.py)　`python ai/run.py trajectory`

## 动手实验

阈值固定为 0，K 从 1 调到 2，找到新增的第二名命中。随后对比正确执行、猜中答案、重复调用三条轨迹。

## 容易忽略的细节

八条教学样本只演示指标计算。真实调参要独立保留测试集，避免在同一批问题上调参和报告效果。

## 面试自测

同一任务有多种合理执行顺序时，应检查哪些约束？
