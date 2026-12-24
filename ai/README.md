# AI 与 Agent 学习示例

这里有 26 个可独立运行的示例。20 个可以离线做实验，6 个使用 LangChain 向你配置的模型发送请求。每次先预测输出，运行后只改一个变量，再对照结果找原因。

| 想弄懂的问题 | 建议路线 |
| --- | --- |
| 我想先让模型回答一句话 | [配置模型](#配置模型) → [单次调用](langchain/chat/main.py) → [流式输出](langchain/stream/main.py) |
| 下一词是怎样选出来的 | [分词](llm/tokenization/main.py) → [注意力](llm/attention/main.py) → [KV 缓存](llm/kv_cache/main.py) → [采样](llm/sampling/main.py) |
| 为什么模型会忘记上一轮 | [消息](llm/messages/main.py) → [滑动窗口](memory/window/main.py) → [模板](langchain/prompt/main.py) → [多轮对话](langchain/history/main.py) |
| 回答错了，是没找到资料，还是看错了资料 | [切块](rag/chunking/main.py) → [TF-IDF](rag/tfidf/main.py) → [检索评测](evaluation/ranking/main.py) → [带引用回答](langchain/rag/main.py) |
| 模型怎么使用程序里的函数 | [参数校验](tool_calling/dispatch/main.py) → [决策循环](agent_loop/step_limit/main.py) → [真实工具调用](langchain/tools/main.py) → [MCP](mcp/stdio/main.py) |
| 如何让任务停下来等我确认 | [确认和去重](harness/confirmation/main.py) → [条件路由](langgraph/routing/main.py) → [断点恢复](langgraph/checkpoint/main.py) |

## 快速开始

项目要求 Python 3.14 或更高版本。Windows PowerShell 从仓库根目录运行以下命令。依赖和版本由 [pyproject.toml](../pyproject.toml) 和 [uv.lock](../uv.lock) 统一管理。

```powershell
uv sync --frozen --inexact
.\.venv\Scripts\Activate.ps1
cd ai
python langchain/prompt/main.py
python llm/attention/main.py
python -m unittest discover -v
```

后续命令都在 `ai/` 下运行。如果没有激活环境，把 `python` 换成 `..\.venv\Scripts\python.exe`。PyCharm 选择仓库的 `.venv\Scripts\python.exe` 后，可以直接右键运行各节的 `main.py`。若本机镜像返回 403，在根目录运行 `uv sync --inexact --default-index https://pypi.org/simple`。

先运行模板，看看带历史和不带历史的两组消息。它们都在本机生成。想看模型如何回应，继续下一节。

## 配置模型

只需编辑 **`ai/.env`**。如果文件还不存在，在 `ai/` 下用下面的命令创建。已有配置会保留。

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
notepad .env
```

[模板](.env.example) 使用 OpenAI 的 API 根地址。按你自己的服务填写以下三项，第二、三行的文字是占位说明。

```dotenv
LLM_BASE_URL=https://api.openai.com/v1
LLM_MODEL=服务商提供的模型ID
LLM_API_KEY=该服务对应的密钥
```

- 适用于支持 OpenAI Chat Completions 接口的服务。换服务时一起核对三项，地址中保留服务要求的路径前缀，去掉末尾的 `/chat/completions`。密钥会发到这里，请确认地址可信。
- 本机兼容服务可用 `http://127.0.0.1:端口/v1`。若本机服务明确无需鉴权，密钥一栏可填 `local`。外部地址使用 HTTPS。
- [客户端](llm_client.py) 根据文件位置加载 `ai/.env`，不会混用系统里的其他密钥。修改后重新运行脚本即可。Git 忽略 `.env`，只在 `.env.example` 中放模板。
- 在线示例会发送问题、示例资料或对话历史，可能计费。请使用虚构数据。超时参数设为 60 秒，SDK 自动重试次数为 0。未填配置时程序会列出缺失字段。

```powershell
python langchain/chat/main.py "用一个例子解释 Python 的 yield"
```

正常时先打印发出的两条消息，再出现 `AIMessage` 及正文，最后打印停止原因和服务返回的 token 用量。没有额外参数时，脚本使用内置问题。回答措辞会变化，应重点检查消息结构和调用次数。

## 一、从字符到下一词

下面的数值都来自手工构造的输入，便于纸笔复算。实际模型还要学习词向量、投影矩阵和输出层等参数。这几节各自隔离一个计算过程。

| 文件 | 运行前先预测 | 动手改一处 |
| --- | --- | --- |
| [tokenization](llm/tokenization/main.py) | 为什么“账”和“单”最先合并？ | 把训练轮数从 3 改为 1，比较“电子账单下载”的词元序列 |
| [attention](llm/attention/main.py) | 第二个位置能看未来时，哪一个 V 对输出影响最大？ | 只把最后一个 V 改为 `[100, 100]`，比较掩码前后的输出 |
| [kv_cache](llm/kv_cache/main.py) | 输入 4 个位置，重算前缀要投影多少次？ | 再追加一个位置，比较两组投影次数和最后一步读取的 K/V 对数 |
| [sampling](llm/sampling/main.py) | 温度从 1 升到 2 后，第一名概率怎样变化？ | 把 `top_p` 从 0.9 改成 0.5，看看剩下几个词 |

**手算一次注意力。** 运行 `python llm/attention/main.py`。查询向量为 `[1, 0]`，每个分数等于 Q 与 K 的点积除以 √2。打开因果掩码后，第三个分数变成负无穷，指数为 0。前两个权重约为 0.67 和 0.33。此时输出是前两个 V 的加权和。只改 V 不会改变权重，改 K 则可能改变权重。

**验证缓存的代价。** 运行 `python llm/kv_cache/main.py`。四步重算需要 1 + 2 + 3 + 4 = 10 次投影，缓存后只做 4 次。两组输出相同。缓存占用额外内存，最后一步仍要读取四对 K/V。这里统计的是投影次数，不能据此推算完整模型的加速倍数。

## 二、消息、模板与真实调用

| 文件 | 模型请求 | 观察重点 |
| --- | --- | --- |
| [llm/messages](llm/messages/main.py) | 0 | 两份请求拥有相同的末句，只有第二份包含工单号 |
| [memory/window](memory/window/main.py) | 0 | 会话 A 加入第三轮时淘汰哪一轮？会话 B 的历史是否受影响？ |
| [langchain/prompt](langchain/prompt/main.py) | 0 | `partial` 固定资料，`MessagesPlaceholder` 展开历史，缺少必填变量时模板直接报错 |
| [langchain/chat](langchain/chat/main.py) | 1 | `invoke` 接受消息列表，返回的 `AIMessage` 同时包含文本和元数据 |
| [langchain/stream](langchain/stream/main.py) | 1 | `prompt \| model \| StrOutputParser()` 依次渲染、生成、取出文本 |
| [langchain/history](langchain/history/main.py) | 每轮 1 次 | 观察发送的历史条数、完整问答对的淘汰，以及清空历史后的请求 |

```powershell
python langchain/stream/main.py "用三步解释生成器"
python langchain/history/main.py
```

**实验 A，首段延迟。** 记下流式输出第一段和全部文本的等待时间，把 `streaming=True` 改成 `False` 重跑。第二次要等 `invoke` 返回完整消息后才能打印。一次文本块可能含有多个词元。若还需要用量，参考单次调用，保留原始消息对象。

**实验 B，对话记忆。** 保留默认第一句，然后输入“我的工单号是什么？”、“/clear”、“我的工单号是什么？”。观察发送的消息条数从 2 到 4，再回到 2。清空后请求里已没有编号。再把窗口改成一轮，试试插入一个无关问题能否使工单号被淘汰。注意助手的回答也可能重复编号。

## 三、工具、结构化输出与执行边界

| 文件 | 模型请求 | 要检查的行为 |
| --- | --- | --- |
| [tool_calling/dispatch](tool_calling/dispatch/main.py) | 0 | 分开验证工具名、字段集合、类型和工单格式 |
| [agent_loop/step_limit](agent_loop/step_limit/main.py) | 0 | 正常需要两步。把上限改成 1，观察拿到结果后为何还没回答 |
| [langchain/structured](langchain/structured/main.py) | 1 | 模型按字段提取类别和编号，Pydantic 检查枚举、格式和多余字段 |
| [langchain/tools](langchain/tools/main.py) | 1 或 2 | 检查调用编号、参数和只读工具返回值，第二次请求让模型组织语言 |
| [mcp/stdio](mcp/stdio/main.py) | 0 | 使用 MCP 2 启动本机子进程，握手、发现工具，再分别查 T01 和 T99 |

```powershell
python langchain/structured/main.py "电子账单怎么下载？"
python langchain/tools/main.py "帮我查 T01 的进度"
python langchain/tools/main.py "帮我查一下进度"
python mcp/stdio/main.py
```

**沿着一次查询读代码。** 服务必须支持工具调用。先看 `bind_tools`，模型收到函数名、说明和参数约束。再看模型的 `tool_calls`，它可能提出查询，也可能直接追问。程序验证后才执行只读函数，至多接受三个调用。最后把原来的助手消息和每个带对应 `tool_call_id` 的 `ToolMessage` 一起发回。第二次调用不再绑定工具，循环到此结束。

结构化提取也使用工具调用协议，返回合法字段即可结束，没有本地查询。给它输入“查询 T99”，对比工具示例如何区分格式正确和工单存在。MCP 示例则由 Python 客户端主动选定工具，独立展示跨进程通信。服务端的标准输出留给协议，调试信息应写入标准错误。

## 四、检索、生成与评测

| 文件 | 实验 |
| --- | --- |
| [embeddings/cosine](embeddings/cosine/main.py) | 缩放向量，比较点积和余弦。检查零向量为何需要单独处理 |
| [rag/chunking](rag/chunking/main.py) | 固定每块 10 个字符，比较重叠 0、2、4 时关键词是否完整以及存储开销 |
| [rag/retrieval](rag/retrieval/main.py) | 从关键词精确匹配开始，观察命中后如何拼接资料 |
| [rag/tfidf](rag/tfidf/main.py) | 用相邻两字作特征，降低常见特征权重，归一化后按余弦排序 |
| [evaluation/hit_rate](evaluation/hit_rate/main.py) | 在三道固定排名题上手算 Hit@1 和 Hit@2 |
| [evaluation/ranking](evaluation/ranking/main.py) | 对同一检索器跑六道题，比较两种最低相似度下的命中率和平均倒数排名 |
| [langchain/rag](langchain/rag/main.py) | 检索在本机完成。命中时调用模型一次，检查引用编号。无资料时直接停止 |

```powershell
python rag/tfidf/main.py
python evaluation/ranking/main.py
python langchain/rag/main.py "电子账单地址怎么改？"
python langchain/rag/main.py "网点几点开门？"
```

**把一次错误拆开看。** 对第一道在线问题，A 讲下载，D 讲邮寄地址。检索器更偏爱“电子账单”这个字面匹配，A 排第一，正确资料 D 排第二。把 `search(question)` 改成 `search(question, k=1)` 再看发给模型的资料。若 D 已丢失，优先处理召回。若 D 在上下文中但答案仍错，再检查生成过程。引用编号合法也不能证明回答忠实于原文。

| 最低相似度 | Hit@1 | Hit@2 | MRR |
| --- | --- | --- | --- |
| 0.15 | 4/6 | 5/6 | 0.750 |
| 0.45 | 4/6 | 4/6 | 0.667 |

每道题只有一个目标文档，排第 r 名贡献 1/r，未召回贡献 0。第一行 MRR 为 (4 + 1/2 + 0) / 6。最后一题“我的报修到哪一步了？”没有共同特征，增加 k 也找不到 B。试着给 B 补一条含“报修”的同义表述，再跑评测，检查其他题是否受影响。这组实验用的是稀疏词频向量，不需要远程嵌入服务。

## 五、工作流、追踪与确认

| 文件 | 观察重点 | 动手实验 |
| --- | --- | --- |
| [langgraph/routing](langgraph/routing/main.py) | 从 START 选择节点，查看节点增量和合并后的状态 | 输入空格，观察为什么会走查询分支，再用 `strip()` 修正 |
| [langgraph/checkpoint](langgraph/checkpoint/main.py) | 通过 `interrupt` 暂停，用同一线程编号和 `Command(resume=...)` 恢复 | 分别批准和拒绝，查看暂停时的下一节点 |
| [tracing/spans](tracing/spans/main.py) | 用同一个 trace_id 关联处理和查询步骤 | 把 `lower()` 改为 `upper()`，比较失败类型和耗时 |
| [harness/confirmation](harness/confirmation/main.py) | 未确认、内容变更、确认成功和重复提交 | 修改草稿后尝试复用旧确认，说明重新确认的必要性 |

运行 `python langgraph/checkpoint/main.py`，在 `interrupt` 前临时加一行打印。恢复时会从节点开头重新执行，因此提交动作单独放在下游节点。示例只在内存中保存检查点和去重信息，进程退出后都会消失。

## 自测与排错

- `python -m unittest -v test_examples` 验证离线算法和边界条件。
- `python -m unittest -v test_langchain` 在本机随机端口启动临时 HTTP 服务，用测试密钥验证六个在线示例。不会读取你的 `.env` 或请求模型供应商。可对照 [测试响应](test_langchain.py) 和终端中的 LangChain 对象。
- 401 时核对密钥和地址是否来自同一服务，404 时检查地址前缀和模型 ID。遇到 400 先跑单次对话，再逐个验证流式和工具能力。429 时检查配额或稍后再试。
- 新增示例沿用 `主题/示例/main.py`。在仓库根目录用 `uv add 包名` 更新依赖，在本页写下预测、运行步骤和可以验证的结果。
