# 14　审批、幂等与超时

[课程目录](../README.md) · 从仓库根目录运行 `python ai/run.py 14`

模拟可信审批快照，绑定用户、编号和内容。SQLite 联合主键去重。只读请求用指数退避，一个总超时覆盖所有尝试。

## 建议阅读顺序

1. [confirmation](confirmation/main.py)　`python ai/run.py confirmation`
2. [retry](retry/main.py)　`python ai/run.py retry`

## 动手实验

模拟首次写入后响应丢失，再次提交相同草稿，数据库应只有一行。换正文后分别测试复用旧确认和重新确认。

## 容易忽略的细节

超时不能证明服务端从未执行。本地事务只覆盖本地报表，外部服务要单独支持幂等或状态查询。

## 面试自测

什么时候可以直接重试，什么时候需要先查执行状态？
