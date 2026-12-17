# Go 学习示例

主模块 `learning/go` 包含 97 个可独立运行的示例，要求 **Go 1.27 或更高版本**。从仓库根目录进入 `go/` 后，运行 `go run ./目录/示例` 即可查看输出。

## 快速开始

```sh
cd go
go version
go mod download
go test ./...
go run ./basics/slices
go run ./memory/gc_basic
go run ./concurrency/overview
```

`go test ./...` 会编译主模块的示例并运行单元测试。它不会执行各示例的 `main()`，也不会进入独立的 [tRPC 模块](trpc/helloworld)。基准测试需要额外传入 `-bench .`。

| 想了解的内容 | 建议从这里开始 |
| --- | --- |
| 基础语法 | [切片](basics/slices) → [结构体](basics/structs) → [接口](basics/interfaces) → [错误处理](basics/errors) |
| 进阶语法 | [泛型栈](advanced/generics) → [类型约束](advanced/constraints) → [迭代器](advanced/iterator) |
| 运行时如何调度任务 | [GMP](runtime/gmp) → [工作窃取](runtime/work_stealing) → [调度日志](runtime/schedtrace) → [执行跟踪](runtime/trace) |
| 字节如何变成消息 | [IO](stdlib/io) → [字节序](stdlib/encoding) → [TCP 分帧](network/tcp_framing) → [WebSocket](network/websocket) |
| GC 为什么回收不了某块内存 | [对象生命周期](memory/gc_basic) → [三色标记](memory/gc_tricolor) → [切片内存滞留](memory/slice_memory) → [GC 调优](memory/gc_tuning) |
| 并发任务如何退出 | [并发概览](concurrency/overview) → [超时与取消](concurrency/context) → [goroutine 泄漏](concurrency/goroutine_leak) |
| 如何定位性能瓶颈 | [逃逸分析](memory/escape_analysis) → [基准测试](performance/benchmark) → [CPU 和堆采样](performance/pprof) |

## 主模块依赖

[go.mod](go.mod) 记录依赖版本，[go.sum](go.sum) 保存下载内容的校验值。并发示例使用 `golang.org/x/sync`，网络示例分别使用 `github.com/coder/websocket`、`google.golang.org/grpc` 和 `github.com/quic-go/quic-go`。

在 `go/` 下运行 `go list -m -u all` 检查可用更新。需要升级时，执行下面的命令并一起提交 `go.mod` 和 `go.sum`。

```sh
go get golang.org/x/sync@latest github.com/coder/websocket@latest google.golang.org/grpc@latest github.com/quic-go/quic-go@latest
go mod tidy
go mod verify
go test ./...
```

## 基础

| 主题 | 示例 |
| --- | --- |
| 声明和运算 | [变量与作用域](basics/variables)、[常量与 iota](basics/constants)、[运算符](basics/operators) |
| 类型、字符串和输出 | [类型](basics/types)、[类型定义与别名](basics/type_definition)、[字符串](basics/strings)、[fmt 常用操作](basics/printing)、[格式化占位符](basics/format_verbs) |
| 控制流和函数 | [if](basics/if)、[switch](basics/switch)、[循环](basics/loops)、[函数](basics/functions) |
| 容器与内置函数 | [数组](basics/arrays)、[切片](basics/slices)、[append](basics/append)、[map](basics/maps)、[new、make、copy、clear 等](basics/builtin) |
| 指针、方法和包 | [指针](basics/pointers)、[结构体](basics/structs)、[接口](basics/interfaces)、[方法和组合](basics/oop)、[包与导入](basics/packages) |
| 清理和错误处理 | [defer](basics/defer)、[错误](basics/errors) |

可以先预测下面几组示例的输出，再从 `go/` 目录运行验证。

- **作用域**　运行 `go run ./basics/variables`。第 3 段解析失败后，为什么外层的 `port` 仍然是 9000？把这一段的 `:=` 改成 `=` 再试。
- **常量与运算**　运行 `go run ./basics/constants`，再看 `go run ./basics/operators` 的二进制输出。试着用 `p &^= Write` 去掉写权限，检查读权限是否保留。
- **类型转换**　运行 `go run ./basics/type_definition`。比较 `UserID` 和 `CustomerID` 的类型输出，观察整数变量 300 转成 `uint8` 后的结果。
- **切片与内置函数**　运行 `go run ./basics/builtin`。对比 `s[:0]` 和 `s` 作为目标切片时 `copy` 的返回值。两者容量相同，为什么复制的元素个数不同？
- **包与导入**　运行 `go run ./basics/packages`。主包通过别名调用 [greeting](basics/packages/greeting)，同时匿名导入 [banner](basics/packages/banner)。删掉匿名导入后，观察第一行输出的变化。Go 禁止循环导入，例如让这两个子包相互导入会导致编译失败。

运行 `go run ./basics/pointers`，观察第 6 段中修改切片首元素后的结果。Go 1.22 起，`for _, v := range vals` 每轮声明独立的变量，`&v` 指向这一轮的副本。改用 `for _, v = range vals` 会复用循环外的变量。要跟踪原切片元素的变化，使用 `&vals[i]`。

## 进阶语法

| 示例 | 内容 |
| --- | --- |
| [generics](advanced/generics) | 用泛型栈反转不同类型的切片，区分空栈和零值 |
| [constraints](advanced/constraints) | 用 `~`、联合类型和 `comparable` 分别约束加法与键比较 |
| [reflection](advanced/reflection) | 比较 Type 和 Kind，读写字段、动态调用方法、创建对象、转换类型，并用标签校验结构体 |
| [iterator](advanced/iterator) | 实现倒序的 `iter.Seq2`，观察 `break` 如何让迭代器停止 |
| [init_order](advanced/init_order) | 从 6 条输出观察导入包、包级变量、`init` 和 `main` 的执行顺序 |
| [functional_options](advanced/functional_options) | 用函数选项设置超时和重试次数，观察重复配置的覆盖顺序 |

运行 `go run ./advanced/reflection`，对照第 5、6 段的输出，观察副本、可寻址的导出字段和未导出字段各自的 `CanAddr`、`CanSet`。第 11 段用 `validate:"required"` 检查姓名是否为空，用 `validate:"min=18"` 检查年龄。可以把下限改为 19，观察原先通过的样例会怎样变化。

运行 `go test ./advanced/reflection -bench BenchmarkReadAge -benchmem`，比较直接读取 `Age`、每次按名称查找和复用字段索引的耗时。后两组复用同一个反射值，索引也在计时前查好。

## 数据结构与运行时原理

下面的模型只演示某个环节，源码注释说明了省略的细节。运行时实现会随 Go 版本变化。

| 示例 | 观察重点 |
| --- | --- |
| [map](internals/map) | Swiss Table 单组查找先比较 7 位指纹，指纹相同后仍须比较完整键 |
| [channel](internals/channel) | 环形缓冲区的读写下标如何回绕，满队列和空队列如何处理 |
| [slice](internals/slice) | 比较候选容量和实际 `append` 结果，观察分配器取整 |
| [interface](internals/interface) | 通过反射观察动态类型、空指针和接口方法调用 |
| [mutex](internals/mutex) | 比较唤醒等待者重新竞争和直接交接锁的区别 |

## 内存管理与 GC

| 示例 | 内容 |
| --- | --- |
| [gc_basic](memory/gc_basic) | 分配 16 MiB 数据，比较保留引用和解除引用后手动 GC 的效果，观察堆大小、累计分配量、GC 次数和暂停时间 |
| [gc_tricolor](memory/gc_tricolor) | 模拟白、灰、黑三种状态，比较两组循环引用的对象能否从根到达 |
| [gc_tuning](memory/gc_tuning) | 分别设置 GOGC 为 50 和 200，在分配量相同的情况下比较自动 GC 次数 |
| [allocator](memory/allocator) | 模拟小对象从 mcache 分配、向 mcentral 补充 span 和向 mheap 申请页 |
| [write_barrier](memory/write_barrier) | 标记期间移动引用，比较开启和关闭写屏障时的漏标情况 |
| [memory_limit](memory/memory_limit) | 通过 `debug.SetMemoryLimit` 调整 GOMEMLIMIT 对应的软限制，比较自动 GC 次数 |
| [gc_trace](memory/gc_trace) | 子进程启用 `GODEBUG=gctrace=1`，比较两条带 `(forced)` 的日志中存活堆的变化 |
| [escape_analysis](memory/escape_analysis) | 对比传入指针和返回局部变量地址时的逃逸分析结果 |
| [memory_alignment](memory/memory_alignment) | 用 `unsafe.Sizeof`、`Alignof` 和 `Offsetof` 观察字段顺序对结构体大小的影响 |
| [slice_memory](memory/slice_memory) | 比较限制切片容量、追加元素和复制数据对底层数组的影响 |
| [sync_pool](memory/sync_pool) | 用 `sync.Pool` 复用临时缓冲区，观察何时需要创建新对象 |

运行 `gc_basic` 时，留意第 3 步和第 4 步的堆大小。两次都手动触发了 GC，只有解除引用后，16 MiB 的对象才可以被回收。累计分配量会保留这次分配记录。运行 `gc_tuning` 时，比较两组实验的自动 GC 次数，具体数值会随运行环境变化。

在 `go/` 目录运行下面的命令，找出 `p does not escape` 和 `moved to heap: shared` 对应的代码。`-l` 关闭内联，便于观察函数边界。

```sh
go run -gcflags="-m -l" ./memory/escape_analysis
```

## 调度与并发

| 示例 | 内容 |
| --- | --- |
| [overview](concurrency/overview) | goroutine、channel、`sync.WaitGroup`、`context` 取消、`panic` 与 `recover`、协程池 |
| [gmp](runtime/gmp) | 对相同的计算任务设置不同的 `GOMAXPROCS`，对比校验和与耗时 |
| [work_stealing](runtime/work_stealing) | 模拟空闲 P 从另一个 P 的本地队列取走一部分任务 |
| [preemption](runtime/preemption) | 只使用一个 P，观察计算循环结束前主 goroutine 能否恢复执行 |
| [stack_growth](runtime/stack_growth) | 递归保留栈帧，观察进程级的 `StackInuse` |
| [schedtrace](runtime/schedtrace) | 子进程开启调度日志，比较繁忙和空闲阶段的 `idleprocs` 和 `runqueue` |
| [trace](runtime/trace) | 在临时目录生成执行跟踪文件，按输出运行 `go tool trace` 查看“处理订单”任务里的两个并发区间 |
| [once](concurrency/once) | 5 个请求通过 `sync.Once` 共享一次初始化的结果 |
| [cond](concurrency/cond) | 两个读者循环检查条件，写入完成后用 `Broadcast` 唤醒全部读者 |
| [semaphore](concurrency/semaphore) | 按权重申请并释放并发名额，超时后停止提交 |
| [deadlock](concurrency/deadlock) | 用 `TryLock` 展示循环等待条件，再统一加锁顺序，示例能自行退出 |
| [graceful_shutdown](concurrency/graceful_shutdown) | 超时或按 Ctrl+C 后停止接单，处理完队列中的任务再退出 |
| [false_sharing](concurrency/false_sharing) | 比较两个原子计数器相邻放置和填充间隔的效果，结果依赖硬件和调度 |
| [goroutine_leak](concurrency/goroutine_leak) | 演示发送方因缺少接收者而阻塞，以及如何通过取消信号退出 |
| [locks](concurrency/locks) | 用 `Mutex`、`RWMutex` 和 `atomic.Int64` 实现并发计数 |
| [race](concurrency/race) | 默认使用原子操作，传入 `-unsafe` 后故意触发数据竞争 |
| [context](concurrency/context) | 正常完成、等待超时和父任务主动取消，配套测试使用 `testing/synctest` 推进虚拟时间 |
| [singleflight](concurrency/singleflight) | 合并同一个 key 的 5 个并发查询，观察前一次查询完成后再次请求的行为 |
| [rate_limit](concurrency/rate_limit) | 用 channel 和 Ticker 实现令牌桶，演示立即拒绝和排队等待 |
| [select](concurrency/select) 和 [select_patterns](concurrency/select_patterns) | `select` 语法，以及超时、取消和非阻塞收发等用法 |
| [workerpool](concurrency/workerpool) | 3 个 worker 通过无缓冲通道接收任务、发送结果。单独的 goroutine 等待全部 worker 退出后关闭结果通道 |
| [errgroup](concurrency/errgroup) | 观察首个错误如何触发取消、`SetLimit(2)` 如何限制并发，以及 200 ms 的任务如何响应 100 ms 的超时 |
| [spinner](concurrency/examples/spinner) | 在主 goroutine 计算时持续显示进度动画 |
| [pipeline1](concurrency/examples/pipeline1)、[pipeline2](concurrency/examples/pipeline2)、[pipeline3](concurrency/examples/pipeline3) | 用 channel 连接各阶段，逐步演示关闭 channel 和封装管道。`pipeline1` 持续输出，按 `Ctrl+C` 停止 |
| [clock1](concurrency/examples/clock1)、[clock2](concurrency/examples/clock2)、[netcat1](concurrency/examples/netcat1) | 串行和并发处理 TCP 时钟连接，用客户端读取时钟输出 |
| [reverb1](concurrency/examples/reverb1)、[reverb2](concurrency/examples/reverb2)、[netcat2](concurrency/examples/netcat2) | 逐条和并发处理 TCP 回声请求，用双向客户端收发消息 |

上面的时钟和回声服务都使用 `localhost:8000`。在一个终端运行其中一个服务端，再在另一个终端运行对应客户端。切换服务端前，按 `Ctrl+C` 停止当前服务端。

在支持 `-race` 的环境下运行下面两条命令。第二条会报告 `DATA RACE` 并以非零状态退出。在 Windows 上需要启用 cgo 并安装兼容的 C 编译器。

```sh
go run -race ./concurrency/race
go run -race ./concurrency/race -unsafe
```

## 常用标准库

| 示例 | 内容 |
| --- | --- |
| [io](stdlib/io) | 组合多个 Reader 和 Writer，按固定长度读取头部 |
| [files](stdlib/files) | 创建临时目录、拼接路径、写入文件、逐行扫描并清理 |
| [json](stdlib/json) | JSON 标签、忽略空值和拒绝未知字段 |
| [time](stdlib/time) | 解析时区，比较一次性 Timer 和周期性 Ticker |
| [slog](stdlib/slog) | 输出结构化 JSON 日志，动态调整级别 |
| [regexp](stdlib/regexp) | 提取捕获组，用替换表达式隐藏数字 |
| [sort](stdlib/sort) | 排序后二分查找，按成绩稳定排序 |
| [encoding](stdlib/encoding) | 比较大小端，转换十六进制和 Base64 |

## 网络编程

以下示例都在同一进程中运行客户端和服务端，使用回环地址和临时端口，演示完自动退出。下载依赖后无需外部服务。

| 示例 | 内容 |
| --- | --- |
| [http](network/http) | 使用 `httptest` 启动 HTTP 服务，读取路径参数并返回 JSON，测试不同路径和请求方法 |
| [udp](network/udp) | 发送两个独立数据报，按来源地址回复 |
| [tcp_framing](network/tcp_framing) | 拆开长度头、合并写入多条消息，用 `io.ReadFull` 按长度还原每一帧 |
| [websocket](network/websocket) | HTTP 升级后在同一条连接上交换两条消息，执行关闭握手 |
| [grpc](network/grpc) | 使用内置健康检查协议调用 `Check`，比较服务就绪和暂停状态，无需安装 protoc |
| [quic](network/quic) | 使用临时自签证书和独立信任池，在同一条连接上创建两条双向流 |

```sh
go run ./network/tcp_framing
go test ./network/tcp_framing -v
go run ./network/quic
```

## 性能分析

| 示例 | 内容 |
| --- | --- |
| [benchmark](performance/benchmark) | 比较切片逐步扩容和预分配容量，关注每次操作的耗时（ns/op）、堆分配字节数（B/op）和堆分配次数（allocs/op） |
| [pprof](performance/pprof) | 在系统临时目录生成 CPU 和堆采样文件。按输出的命令查看 `checksum` 的 CPU 占比和 `main` 中分配的 8 MiB 数据 |

```sh
go test ./performance/benchmark -bench . -benchmem
go test ./concurrency/false_sharing -bench . -cpu 2
go run ./performance/pprof
```

## 工具

- [map_prealloc](tools/map_prealloc) 比较创建大 map 时预分配容量对耗时的影响。
- [host_modify](tools/host_modify) 会切换系统 hosts 文件中指定主机名的映射。运行前先查看代码里的目标主机名和 IP。

## tRPC 后端示例

[trpc/helloworld](trpc/helloworld) 使用独立的 [go.mod](trpc/helloworld/go.mod) 和 [go.sum](trpc/helloworld/go.sum)。运行前需要能访问 `git.code.oa.com` 和 `git.woa.com` 的私有模块。协议代码通过 `replace` 指向本地 [stub](trpc/helloworld/stub/git.woa.com/trpcprotocol/test/helloworld)。

在 `go/` 目录下执行以下命令。启动前先停止占用 8000 端口的时钟或回声服务。

```sh
cd trpc/helloworld
go mod download
go test ./...
go run .
```

另开一个终端，进入同一个 `go/trpc/helloworld/` 目录，执行 `go run ./cmd/client` 调用 `SayHello`。如果修改了 [trpc_go.yaml](trpc/helloworld/trpc_go.yaml) 中的监听地址，还要同步修改 [客户端](trpc/helloworld/cmd/client/main.go) 中写死的 `127.0.0.1:8000`。

[greeter_test.go](trpc/helloworld/greeter_test.go) 直接调用 `SayHello`，检查普通消息、中文消息和空字符串对应的回复。在此模块目录运行 `go test -run TestGreeterSayHello -v .`，无需启动服务端，编译时仍需私有依赖。
