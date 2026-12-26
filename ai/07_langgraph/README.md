# 07　条件路由与持久化

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 07`

节点返回局部状态更新。interrupt 暂停后关闭 SQLite，重建图，用原来的 thread_id 和 Command(resume=...) 恢复。演示结束后清理临时库。

## 建议阅读顺序

1. [routing](routing/main.py)　`python ai/run.py routing`
2. [checkpoint](checkpoint/main.py)　`python ai/run.py checkpoint`

## 动手实验

在 interrupt 前后分别打印一次，数一数批准一次时各打印几次。比较批准和取消的生成结果。

## 容易忽略的细节

恢复会从节点开头重跑。写入应移到独立的下游节点并支持幂等。

## 面试自测

线程编号、用户身份和业务幂等键各解决什么问题？
