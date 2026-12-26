# 05　手写工具循环

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 05`

跟读 [run](../banklab/loop.py)。模型提出请求，程序执行，再用相同的 tool_call_id 送回工具结果，下一轮才能生成最终答案。离线策略固定查询六月，金额来自工具。

## 建议阅读顺序

1. [step_limit](step_limit/main.py)　`python ai/run.py step_limit`

## 动手实验

设置 rounds=1 和 tool_limit=0，前者执行后没有最终回复，后者执行前便停止。参照 test_multi_tool 构造一轮两个请求。

## 容易忽略的细节

模型轮数和工具调用数可能不同。批量操作前要检查整批预算。

## 面试自测

怎样区分合理重试和模型反复调用同一工具？
