# 03　模板与信任边界

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 03`

ChatPromptTemplate 分开角色和变量，MessagesPlaceholder 插入历史。资料中的花括号和命令只出现在用户消息里。

## 建议阅读顺序

1. [template](template/main.py)　`python ai/run.py template`

## 动手实验

移除 history，再把可选占位符改为必填，观察缺参行为。

## 容易忽略的细节

提示词无法代替权限校验。外部文档可能带有与任务无关的指令。

## 面试自测

为什么不把原始网页拼进系统指令？
