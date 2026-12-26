# 12　跨进程工具调用

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 12`

客户端启动 [MCPServer](stdio/server.py) 子进程，初始化会话、列举工具、调用 monthly_total。服务端复用第 04 章校验。

## 建议阅读顺序

1. [stdio](stdio/main.py)　`python ai/run.py stdio`

## 动手实验

打印工具的 input_schema，再请求 2026-07。观察合法协议返回的业务错误。

## 容易忽略的细节

服务端 stdout 专供协议使用。MCP 2.4.1 客户端读取 structured_content，服务端以具体的字典类型声明结构化结果。

## 面试自测

模型、客户端和服务端各负责哪一步？身份校验放在哪里？
