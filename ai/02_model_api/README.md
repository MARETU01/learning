# 02　请求与消息协议

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 02`

顺序观察 system、user 和 assistant。联网使用原生 OpenAI SDK，输出 usage 和总耗时。

## 建议阅读顺序

1. [messages](messages/main.py)　`python ai/run.py messages`

## 动手实验

删掉第一轮问答，比较请求。联网时观察输入 token 数和回复变化。

## 容易忽略的细节

离线固定响应只用于展示消息形状，删除历史不会改变预设答案。

## 面试自测

客户端总耗时与模型生成耗时可能差在哪里？
