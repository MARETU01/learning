# Go 学习示例

本模块需要 Go 1.25 或更新版本。从仓库根目录进入 `go/`，用 `go run ./目录/示例` 运行基础、并发和工具示例。

```sh
cd go
go run ./basics/slices
go run ./concurrency/overview
go test ./...
```

`go test ./...` 检查本模块内的示例能否编译。后端项目有自己的 `go.mod`，可以在各自目录运行该命令。

## 基础

| 主题 | 示例 |
| --- | --- |
| 类型、字符串和输出 | [类型](basics/types)、[字符串](basics/strings)、[fmt 常用操作](basics/printing)、[格式化占位符](basics/format_verbs) |
| 控制流和函数 | [if](basics/if)、[switch](basics/switch)、[循环](basics/loops)、[函数](basics/functions) |
| 容器 | [数组](basics/arrays)、[切片](basics/slices)、[append](basics/append)、[map](basics/maps) |
| 指针、自定义类型和方法 | [指针](basics/pointers)、[结构体](basics/structs)、[接口](basics/interfaces)、[方法和组合](basics/oop) |
| 清理和错误处理 | [defer](basics/defer)、[错误](basics/errors) |

## 并发

| 示例 | 内容 |
| --- | --- |
| [overview](concurrency/overview) | goroutine、channel、`sync.WaitGroup`、`context` 取消、`panic` 与 `recover`、协程池 |
| [select](concurrency/select) 和 [select_patterns](concurrency/select_patterns) | `select` 语法，以及超时、取消和非阻塞收发等用法 |
| [workerpool](concurrency/workerpool) 和 [errgroup](concurrency/errgroup) | 任务分发、并发限流、错误传播和取消 |
| [spinner](concurrency/examples/spinner) | 在主 goroutine 计算时持续显示进度动画 |
| [pipeline1](concurrency/examples/pipeline1)、[pipeline2](concurrency/examples/pipeline2)、[pipeline3](concurrency/examples/pipeline3) | 用 channel 连接各阶段，逐步演示关闭 channel 和封装管道。`pipeline1` 持续输出，按 `Ctrl+C` 停止 |
| [clock1](concurrency/examples/clock1)、[clock2](concurrency/examples/clock2)、[netcat1](concurrency/examples/netcat1) | 串行和并发处理 TCP 时钟连接，用客户端读取时钟输出 |
| [reverb1](concurrency/examples/reverb1)、[reverb2](concurrency/examples/reverb2)、[netcat2](concurrency/examples/netcat2) | 逐条和并发处理 TCP 回声请求，用双向客户端收发消息 |

TCP 服务端都使用 `localhost:8000`。在一个终端运行其中一个服务端，再在另一个终端运行对应客户端。切换服务端前，按 `Ctrl+C` 停止当前服务端。

## 工具

- [map_prealloc](tools/map_prealloc) 比较创建大 map 时预分配容量对耗时的影响。
- [host_modify](tools/host_modify) 会切换系统 hosts 文件中指定主机名的映射。运行前先查看代码里的目标主机名和 IP。

## 后端示例

- [gin_example](gin_example/README.md) 提供 Gin HTTP 接口，接入 Kafka 和 MySQL。
- [go-zero](go-zero) 的 `demo1` 和 `demo2` 各有一个 gRPC 服务和一个 HTTP 网关。
- [trpc/helloworld](trpc/helloworld) 提供 tRPC 服务端、客户端和单测，需要内网 Go 模块。
