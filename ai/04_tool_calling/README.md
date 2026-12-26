# 04　工具定义与参数校验

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 04`

先读 [分发器](../banklab/tools.py)。白名单选工具，Pydantic 检查月份并拒绝额外字段。身份由调用方提供。

## 建议阅读顺序

1. [dispatch](dispatch/main.py)　`python ai/run.py dispatch`

## 动手实验

把 user 改为 bob，六月金额应为 700 分。再把 user 放进工具 JSON，预期被拒绝。

## 容易忽略的细节

Schema 引导生成，执行前仍需验证。金额按整数分求和。

## 面试自测

模型不传用户 ID，服务怎样确定数据归属？
