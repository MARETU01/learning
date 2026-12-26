# 18　FastAPI 本地综合实验

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 18`

六月支出调用第 05 章的离线循环，账单下载和卡片挂失走第 09 章检索。三种请求带上第 17 章的追踪信息。默认通过 TestClient 在进程内验证。

## 建议阅读顺序

1. [api](api/main.py)　`python ai/run.py api`

## 动手实验

运行 python ai/run.py api --serve，打开 http://127.0.0.1:8000/docs 。向 POST /ask 发送卡片挂失问题，核对 D2 证据。向 POST /stream 发送六月支出，检查 start、tool、answer 事件。用 Ctrl+C 退出。

## 容易忽略的细节

SSE 推送执行阶段。固定模拟用户，未实现登录、限流或持久任务队列，仅供本地练习。

## 面试自测

客户端断线重连怎样继续读取同一任务且不重复调用工具？
