# 11　会话窗口与跨会话偏好

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 11`

对话按用户和线程分区，偏好只按用户分区。再用 LangGraph InMemoryStore 的 namespace 和 key 实现偏好读写及遗忘。

## 建议阅读顺序

1. [window](window/main.py)　`python ai/run.py window`
2. [store](store/main.py)　`python ai/run.py store`

## 动手实验

为 alice 新开会话，确认能取到偏好却看不到旧消息。bob 使用相同线程名也不应泄漏数据。

## 容易忽略的细节

跨会话可见和重启后可用是两个维度。这里的内存数据随进程退出消失。

## 面试自测

长期记忆出现互相冲突的偏好时如何更新？
