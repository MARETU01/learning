# Agent 开发实验室

从“六月花了多少钱”开始。先让 Python 执行一次只读查询，再让模型请求工具、读取结果，最后把查询和带引用的问答交付为本地 API。全程使用虚构账户和条款。

## 第一次运行

所有命令从仓库根目录执行。沿用根目录的 Python 3.14+、[pyproject.toml](../pyproject.toml) 和 [uv.lock](../uv.lock)。已有同步好的环境可跳过安装。PowerShell 下可以直接用虚拟环境解释器，或激活环境后用 `python`。

```powershell
uv sync --locked --default-index https://pypi.org/simple
.\.venv\Scripts\Activate.ps1
python ai/run.py
python ai/run.py 05
python ai/run.py tools
python ai/run.py all
python -m unittest discover -s ai -v
```

若无法激活，直接执行 `.\.venv\Scripts\python.exe ai/run.py 05`。使用 [run.py](run.py) 统一加载 [banklab](banklab/) 共享代码。两位数字运行整章，示例名运行单个实验。直接点开深层的 main.py 执行可能找不到共享包。

**先花 20 分钟看完一条请求。**

1. `python ai/run.py dispatch`。判断哪一个输入能通过校验。观察身份来自哪里。
2. `python ai/run.py step_limit`。先看到只允许一轮的预期失败，再看到完整调用。找到工具请求和返回共有的编号。
3. `python ai/run.py tools`。查询同一个月，比较框架接管了哪些循环逻辑。
4. `python ai/run.py trajectory`。三份轨迹都给出 4000 分，只有一份按预期调用了一次工具。
5. `python ai/run.py checkpoint`。模拟审批中断，关闭连接后从 SQLite 恢复，分别走批准和拒绝两条路径。

## 八周学习顺序

每章链接包含源码、观察要点、动手实验、常见错误和面试问题。整章批量运行按文件夹名称排序，学习时可按表内顺序单独运行。

| 周 | 章节 | 可运行示例 |
| --- | --- | --- |
| 1 | [01 从分词到生成](01_llm/README.md) | [tokenization](01_llm/tokenization/main.py) · [attention](01_llm/attention/main.py) · [kv_cache](01_llm/kv_cache/main.py) · [sampling](01_llm/sampling/main.py) |
| 1 | [02 请求与消息协议](02_model_api/README.md) | [messages](02_model_api/messages/main.py) |
| 1 | [03 模板与信任边界](03_prompt/README.md) | [template](03_prompt/template/main.py) |
| 2 | [04 工具定义与参数校验](04_tool_calling/README.md) | [dispatch](04_tool_calling/dispatch/main.py) |
| 2 | [05 手写工具循环](05_agent_loop/README.md) | [step_limit](05_agent_loop/step_limit/main.py) |
| 3 | [06 用 LangChain 重建客服](06_langchain/README.md) | [chat](06_langchain/chat/main.py) · [history](06_langchain/history/main.py) · [stream](06_langchain/stream/main.py) · [structured](06_langchain/structured/main.py) · [tools](06_langchain/tools/main.py) |
| 3 | [07 条件路由与持久化](07_langgraph/README.md) | [routing](07_langgraph/routing/main.py) · [checkpoint](07_langgraph/checkpoint/main.py) |
| 4 | [08 向量与相似度](08_embedding/README.md) | [cosine](08_embedding/cosine/main.py) |
| 4 | [09 检索、融合与引用](09_rag/README.md) | [chunking](09_rag/chunking/main.py) · [retrieval](09_rag/retrieval/main.py) · [tfidf](09_rag/tfidf/main.py) · [hybrid](09_rag/hybrid/main.py) · [grounded](09_rag/grounded/main.py) |
| 4 | [10 上下文预算](10_context/README.md) | [budget](10_context/budget/main.py) |
| 5 | [11 会话窗口与跨会话偏好](11_memory/README.md) | [window](11_memory/window/main.py) · [store](11_memory/store/main.py) |
| 5 | [12 跨进程工具调用](12_mcp/README.md) | [stdio](12_mcp/stdio/main.py) |
| 5 | [13 按需加载操作说明](13_skills/README.md) | [router](13_skills/router/main.py) |
| 6 | [14 审批、幂等与超时](14_harness/README.md) | [confirmation](14_harness/confirmation/main.py) · [retry](14_harness/retry/main.py) |
| 6 | [15 多角色并行分工](15_multi_agent/README.md) | [parallel](15_multi_agent/parallel/main.py) |
| 7 | [16 检索排名与任务验收](16_evaluation/README.md) | [hit_rate](16_evaluation/hit_rate/main.py) · [ranking](16_evaluation/ranking/main.py) · [trajectory](16_evaluation/trajectory/main.py) |
| 7 | [17 执行追踪与故障定位](17_observability/README.md) | [spans](17_observability/spans/main.py) |
| 8 | [18 FastAPI 本地综合实验](18_deployment/README.md) | [api](18_deployment/api/main.py) |

## 离线和联网分别验证什么

默认模式使用标准库计算、真实框架和本地模拟数据。第 02、05、06、15 章的模型决策或文字使用固定策略与回放。第 09 章的混合检索预置向量排名，离线问答直接摘录。MCP 会启动本机 Python 子进程，检查点使用临时数据库，FastAPI 默认在进程内测试。运行 `all` 不需要 API Key，也不会启动常驻服务。

只有显式指定单个支持的示例并加 `--live` 才会调用配置的模型，可能产生费用。把 [.env.example](.env.example) 复制为 `ai/.env`，已有文件时只补缺项。填写 `OPENAI_API_KEY`、`OPENAI_MODEL`，兼容 Chat Completions 的服务可指定 `OPENAI_BASE_URL`。混合检索单独填写 `OPENAI_EMBEDDING_MODEL`。进程环境变量优先。只使用可信地址和虚构数据。

| 实验 | 接口能力与观察点 |
| --- | --- |
| `messages`、`chat`、`history`、`stream` | 原生 SDK、LangChain、两轮历史和流式增量。检查模型是否支持流式输出。 |
| `step_limit`、`tools` | 需要工具调用。比较手写循环与 create_agent。 |
| `structured`、`grounded` | 使用函数调用返回 Pydantic 对象。检查金额类型、引用编号和原文。 |
| `hybrid` | 需要 embeddings 接口。每次重新嵌入五条资料和两个问题。 |
| `parallel` | 两个角色并发发起独立请求。 |

```powershell
python ai/run.py chat --live
python ai/run.py step_limit --live
python ai/run.py tools --live
python ai/run.py hybrid --live
```

可把 [脚本回放](banklab/models.py) 与 [原生消息循环](banklab/loop.py) 放在一起读。离线测试能验证执行顺序和异常处理，真实模型的工具选择准确率、速度和成本要另外测量。

## 第八周交付

运行 `python ai/run.py api --serve`，另开终端请求本地服务。也可以打开 [交互文档](http://127.0.0.1:8000/docs) 试用。按 Ctrl+C 停止。

```powershell
$body = @{ question = "六月支出" } | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8000/ask -ContentType 'application/json; charset=utf-8' -Body $body
```

| POST 接口 | 行为 |
| --- | --- |
| `/ask` | 返回答案和执行追踪。支持“六月支出”“账单下载”“卡片挂失”。 |
| `/stream` | 以 SSE 推送开始、工具或检索、答案三个阶段。 |
| 其他问题或多余字段 | 请求体校验失败，返回 422。 |

**综合作业**　为五月与六月新增支出对比。先增加一个请求类型，让模型提议或脚本构造两次只读调用，按月份聚合工具结果。为漏查、重复、月份错配各写一个失败用例。最后比较两种模式的轨迹和延迟。验收时，五月为 2500 分、六月为 4000 分、差额为 1500 分。不要从最终回复里反推工具是否执行过。

## 参考资料

- [LangChain Agents](https://docs.langchain.com/oss/python/langchain/agents) 和 [内置中间件](https://docs.langchain.com/oss/python/langchain/middleware/built-in) 对应第 06 章。
- [LangGraph 中断与恢复](https://docs.langchain.com/oss/python/langgraph/interrupts) 对应第 07、14 章，重点看重跑和副作用。
- [Embedding 接口](https://docs.langchain.com/oss/python/integrations/embeddings/index) 与 [短期记忆](https://docs.langchain.com/oss/python/langchain/short-term-memory) 对应第 08～11 章。
- [MCP Python SDK](https://github.com/modelcontextprotocol/python-sdk) 对应第 12 章。代码按当前锁文件里的 mcp 2.4.1 编写。
- [Building effective agents](https://www.anthropic.com/research/building-effective-agents) 与 [Demystifying evals](https://www.anthropic.com/research/demystifying-evals-for-ai-agents) 对应第 15、16 章。
