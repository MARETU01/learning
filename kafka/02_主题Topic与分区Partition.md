# 02 主题Topic与分区Partition

创建一个有 3 个分区、每个分区有 3 个副本的主题，观察 Kafka 如何分配 Leader。

## 准备

在宿主机执行。已进入容器可跳过这一步。

```bash
docker exec -it kafka-19094 bash
```

在容器内复制下面这段。后续步骤在同一个 Bash 中按顺序执行，新开终端时重新设置变量。

```bash
export PATH="/opt/kafka/bin:$PATH"
server=kafka-3.maretu.top:9092
cfg=/mnt/shared/config/client.properties
topic=learn-topics
```

## 创建练习主题

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --create --if-not-exists --topic "$topic" \
    --partitions 3 --replication-factor 3
```

`--if-not-exists` 允许重复执行创建命令。已有主题会保留原来的分区数和配置。

## 1. 查看分区分布

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --describe --topic "$topic"
```

先看首行的 `PartitionCount` 和 `ReplicationFactor`，再逐行查看分区。

| 字段 | 观察重点 |
| --- | --- |
| Partition | 0、1、2 各自维护独立的追加日志 |
| Leader | 当前处理这个分区读写的节点，比较三个分区各由谁负责 |
| Replicas | 分区副本所在的节点，首个节点为首选 Leader |
| Isr | 跟得上 Leader 的同步副本，健康时应包含三个节点 |

## 2. 检查每个分区的末尾

```bash
kafka-get-offsets.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --time latest
```

新建的空主题应有三行，格式为 `主题:分区:末尾位置`。

```text
learn-topics:0:0
learn-topics:1:0
learn-topics:2:0
```

## 选做 · 扩分区

**这一步会永久增加练习主题的分区数。** 常规扩分区操作无法缩回，只在想做扩容实验时执行。

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --alter --topic "$topic" --partitions 5
```

再运行第 1 步，确认新增分区 3 和 4。已有记录不会重新分布。按 key 的哈希值对分区数取模时，同一个 key 今后可能被分配到不同分区。如果依赖严格的订单顺序，应提前规划分区数，或停写并排空旧数据再切换。

---

上一课 [01 连接与服务管理](01_连接与服务管理.md) · [课程目录](README.md) · 下一课 [03 生产者Producer与消费者Consumer](03_生产者Producer与消费者Consumer.md)
