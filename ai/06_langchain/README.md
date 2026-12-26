# 06　用 LangChain 重建客服

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 06`

对照 invoke 的 AIMessage、两轮历史、流式文本和 Receipt 解析。最后看 create_agent 如何调度工具，ModelCallLimitMiddleware 如何限定运行轮数。

## 建议阅读顺序

1. [chat](chat/main.py)　`python ai/run.py chat`
2. [history](history/main.py)　`python ai/run.py history`
3. [stream](stream/main.py)　`python ai/run.py stream`
4. [structured](structured/main.py)　`python ai/run.py structured`
5. [tools](tools/main.py)　`python ai/run.py tools`

## 动手实验

将 [回放](../banklab/models.py) 中的月份改成五月，比较工具返回值和预录回答。与第 05 章逐条对照 human、ai、tool、ai。

## 容易忽略的细节

回放模型不能验证推理质量。流式 chunk 也不一定等于一个 token。

## 面试自测

限制三次模型调用为何不能保证只执行三次工具？
