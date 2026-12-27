# Kafka 命令与实验

和 [Redis 笔记](../redis/) 一样，每课把命令和中文解释放在一起。可以按编号阅读，也可以单独运行任意一课。先试 **03 → 04 → 07**，观察消息读完后是否还在、相同订单号落到哪个分区、消费者追上进度时哪些数字会变。

## 快速开始

脚本使用 Apache Kafka 4.1.1 自带的命令行工具，连接 `localhost:9092`。请使用独立的本地练习集群。脚本会创建或复用 `learn-` 开头的主题和消费组，追加数据、提交进度。第 09 课会修改练习主题的保留策略，第 15 课会写入 2000 条小消息。重置位点的实际执行命令只在注释中。

### 用 Docker 练习

在仓库根目录打开 PowerShell 或 Linux/macOS 终端。下面的命令启动单节点 KRaft，把本目录复制进容器。宿主机无需安装 Java 或 Kafka。

```sh
docker run -d --name kafka-learning -p 127.0.0.1:9092:9092 apache/kafka:4.1.1
docker cp ./kafka kafka-learning:/tmp/
docker exec -it -w /tmp/kafka kafka-learning bash
```

进入容器后执行以下命令。每开一个新终端都需要重新进入容器并设置 PATH。

```bash
export PATH="/opt/kafka/bin:$PATH"
bash 01_*.sh
bash 03_*.sh
```

第 01 课应输出版本号、ClusterId 和 LeaderId。如果刚启动还连不上，在宿主机用 `docker logs --tail 30 kafka-learning` 检查启动进度，再试一次。第 03 课首次运行会两次打印下面这对消息。

```text
Partition:0  Offset:0  hello kafka
Partition:0  Offset:1  {"orderId":101,"status":"created"}
```

输入 `exit` 退回宿主机。用 `docker stop kafka-learning` 暂停练习，下次执行 `docker start kafka-learning` 后再用上面的 `docker exec` 进入。修改脚本后重新执行 `docker cp`。本例没有挂载数据卷，删除容器会一并删除练习数据。

### 已有 Kafka 二进制包

在 Linux、macOS 或 WSL 的 Bash 中使用 JDK 17+。进入解压后的 Kafka 4.1.1 目录，仅在首次初始化全新的本地数据目录时执行格式化。

```bash
bin/kafka-storage.sh format --standalone -t "$(bin/kafka-storage.sh random-uuid)" -c config/server.properties
bin/kafka-server-start.sh config/server.properties
```

另开终端，进入本仓库的 `kafka/` 目录，将下方示例路径换成实际解压路径。已经启动本地服务时，直接从这里开始。

```bash
export PATH="/opt/kafka_2.13-4.1.1/bin:$PATH"
bash 01_*.sh
bash 03_*.sh
```

## 选课

| 命令笔记 | 动手验证的问题 |
| --- | --- |
| [01 连接与服务管理](01_连接与服务管理.sh) | 怎么区分本地命令可用和服务端可连接？ |
| [02 主题Topic与分区Partition](02_主题Topic与分区Partition.sh) | 一个主题有几条独立日志？ |
| [03 生产者Producer与消费者Consumer](03_生产者Producer与消费者Consumer.sh) | 为什么同样两条消息能读两次？ |
| [04 消息Key与分区顺序](04_消息Key与分区顺序.sh) | 同一笔订单的状态如何保持顺序？ |
| [05 偏移量Offset与定点读取](05_偏移量Offset与定点读取.sh) | 怎样只读取本轮的第二条消息？ |
| [06 消费者组与再均衡](06_消费者组与再均衡.sh) | 两个服务怎样各收一份消息？同组怎样分工？ |
| [07 消费进度与消息积压Lag](07_消费进度与消息积压Lag.sh) | 如何看懂积压从 2 降到 0？ |
| [08 重置位点与消息回放](08_重置位点与消息回放.sh) | 回退一条消息前如何预览新位置？ |
| [09 日志分段与保留策略](09_日志分段与保留策略.sh) | 消费者停机时旧日志还会被清理吗？ |
| [10 日志压缩与墓碑消息](10_日志压缩与墓碑消息.sh) | 如何用一串更新恢复当前用户表？ |
| [11 副本与高可用ISR](11_副本与高可用ISR.sh) | 三个副本中掉线两个还能写入吗？ |
| [12 可靠投递与幂等性](12_可靠投递与幂等性.sh) | 开启幂等后为什么仍能收到两笔相同付款？ |
| [13 事务消息与隔离级别](13_事务消息与隔离级别.sh) | 为什么只看到三条记录，末尾位置却是 4？ |
| [14 失败重试与死信队列](14_失败重试与死信队列.sh) | 如何保留坏数据和来源位置，方便修复？ |
| [15 批处理压缩与性能测试](15_批处理压缩与性能测试.sh) | 如何比较两种压缩设置的延迟？ |
| [16 集群检查与常见故障排查](16_集群检查与常见故障排查.sh) | 如何区分写入停滞、消费卡住和下游故障？ |
| [17 实战_爬虫数据清洗与统计](17_实战_爬虫数据清洗与统计.sh) | 同一批价格怎样生成最新价格表和去重均价？ |

## 从 Redis Stream 过渡到 Kafka

对照 [Redis 第 09 课](../redis/09_发布订阅与Stream.sh)，可以用同一个问题串起几组命令。

| 想做什么 | Redis Stream | Kafka |
| --- | --- | --- |
| 追加数据 | `XADD` | Producer 向某个分区追加记录 |
| 定点读取 | `XRANGE` 指定 ID | 指定 Topic、Partition 和 Offset，见第 05 课 |
| 分工处理 | `XREADGROUP` | 同一普通消费组的成员分配分区，见第 06 课 |
| 记录进度 | `XACK` 从待处理列表移除指定条目 | 普通消费组按分区提交下一次读取的位置，见第 07 课 |
| 清理历史 | `XTRIM` | 按时间、容量清理日志段，或按 key 保留状态，见第 09、10 课 |

例如，同一分区的 10、11、12 三条记录并行处理，11 还没完成时就提交 13，重启会从 13 开始，遗漏 11。要等到所有更早的记录都处理成功，再推进该分区的提交位置。

## 复练与参考

- 每课用独立主题。示例输出按首次运行编写，重跑会保留历史数据。需要从零开始时，可以在脚本里换一组新的主题名和消费组名。
- 单节点方便观察读写与消费进度。第 11 课的多副本故障场景用推演说明。第 17 课用模拟数据，无需连接爬虫或数据库。
- 对照官方文档查参数时请选择 4.1 版本。可从 [快速开始](https://kafka.apache.org/41/getting-started/quickstart/)、[主题和消费组管理](https://kafka.apache.org/41/operations/basic-kafka-operations/)、[主题配置](https://kafka.apache.org/41/configuration/topic-configs/) 和 [生产者配置](https://kafka.apache.org/41/configuration/producer-configs/) 入手。
