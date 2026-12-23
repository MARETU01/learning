# AI 与 Agent 学习示例

沿用 [Go 示例](../go/README.md) 的组织方式，每个 `主题/示例/main.py` 可以独立运行。示例使用虚构的客服工单和账单资料，无需 API Key，也不会访问真实业务系统。

## 快速开始

在仓库根目录同步依赖，然后进入 `ai/`。项目要求 Python 3.14 或更高版本，默认安装 `ai` 依赖组。`--inexact` 会保留虚拟环境中额外安装的包。

```sh
uv sync --frozen --inexact
cd ai
python agent_loop/step_limit/main.py
python -m unittest -v test_examples
```

以下命令均在 `ai/` 下运行，使用仓库的虚拟环境。在 Windows PowerShell 中，如果没有激活虚拟环境，可将 `python` 换成 `..\.venv\Scripts\python.exe`。

先观察第一段输出。第 1 步查询工单，第 2 步根据结果结束。第二段模拟模型重复调用工具，程序在第 3 步停止。试着将 `run(repeat=True)` 改为 `run(repeat=True, max_steps=1)`，再预测输出。

## 学习顺序

### 1. 从消息到一次完整的工具调用

下面的示例只使用标准库，模型决策由固定规则模拟。点击文件名查看代码，用 `python 路径` 运行。

| 示例 | 动手实验 |
| --- | --- |
| [llm/messages/main.py](llm/messages/main.py) | 比较两次提交的消息，哪一次能看出用户指的是哪个工单？ |
| [tool_calling/dispatch/main.py](tool_calling/dispatch/main.py) | 增加一个多余参数，观察程序在哪里拒绝调用。 |
| [agent_loop/step_limit/main.py](agent_loop/step_limit/main.py) | 让模型重复调用，比较正常退出和达到上限时的执行步骤。 |
| [memory/window/main.py](memory/window/main.py) | 将窗口缩到一轮，检查两个会话各自保留的内容。 |

### 2. 检索与评测

| 示例 | 动手实验 |
| --- | --- |
| [embeddings/cosine/main.py](embeddings/cosine/main.py) | 缩放手工构造的向量，观察长度与方向分别如何影响分数。 |
| [rag/retrieval/main.py](rag/retrieval/main.py) | 查看关键词命中后拼出的提示词。把“电子账单”改为“对账单”，观察未命中时的处理。 |
| [evaluation/hit_rate/main.py](evaluation/hit_rate/main.py) | 对同一组模拟排名比较 Hit@1 和 Hit@2，找出增加 k 后仍未命中参考文档的那道题。 |

这里的检索实验只构建上下文，评测只检查参考文档是否进入前 k 条。两者都没有生成或评价最终答案。

### 3. 用框架实现

这三个脚本使用真实的 Python SDK。依赖统一声明在根目录 [pyproject.toml](../pyproject.toml) 的 `ai` 组中，版本由 [uv.lock](../uv.lock) 锁定。同步后可直接运行。

```sh
python langchain/prompt/main.py
python langgraph/routing/main.py
python mcp/stdio/main.py
```

若本机配置的镜像返回 403，可在仓库根目录运行 `uv sync --inexact --default-index https://pypi.org/simple`。

| 示例 | 观察重点 | 参考 |
| --- | --- | --- |
| [langchain/prompt/main.py](langchain/prompt/main.py) | 对比手写消息和模板渲染的角色与内容 | [ChatPromptTemplate](https://reference.langchain.com/python/langchain-core/prompts/chat/ChatPromptTemplate) |
| [langgraph/routing/main.py](langgraph/routing/main.py) | 用空编号、有效编号和未知编号走一遍条件分支 | [LangGraph 快速入门](https://docs.langchain.com/oss/python/langgraph/quickstart) |
| [mcp/stdio/main.py](mcp/stdio/main.py) | 客户端自动启动本地子进程，发现并调用 `ticket_status`，无需手动启动服务 | [MCP Python SDK](https://github.com/modelcontextprotocol/python-sdk/tree/v1.x) |

### 4. 追踪与执行控制

| 示例 | 动手实验 |
| --- | --- |
| [tracing/spans/main.py](tracing/spans/main.py) | 用相同的 trace_id 找到失败的步骤。把 `lower()` 换成 `upper()`，对比两次日志。 |
| [harness/confirmation/main.py](harness/confirmation/main.py) | 分别尝试未确认、确认后修改、正常提交和重复提交。去重记录只在本次进程中有效。 |

## 添加新示例

在对应主题下新建 `示例名/main.py`，用文件开头的说明写清要验证的问题，在本页补充入口。需要额外依赖时，在仓库根目录运行 `uv add --group ai 包名`。把可重复检查的行为补到 [test_examples.py](test_examples.py)，这里的测试只依赖标准库。
