# 11 副本与高可用ISR

在三个节点上查看数据副本和元数据副本，推演节点掉线对写入的影响。无需停止任何容器。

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
topic=learn-replicas
```

## 创建练习主题

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --create --if-not-exists --topic "$topic" \
    --partitions 2 --replication-factor 3 \
    --config min.insync.replicas=2
```

## 1. 查看数据副本

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --describe --topic "$topic"
```

每个分区都有自己的 Leader，Follower 向它拉取数据。逐行对比 `Replicas` 和 `Isr`，健康时每个分区的三个副本都应在 ISR 中。`min.insync.replicas=2` 要求使用 `acks=all` 的写入至少有两个同步副本。

## 2. 查看元数据副本

```bash
kafka-metadata-quorum.sh --bootstrap-server "$server" --command-config "$cfg" describe --replication
```

从 `Status` 找到元数据 Leader，比较各节点的 `LogEndOffset` 和 `Lag`。控制器通过多数派选举 Leader，负责管理分区分配等元数据。再对照第 1 步，看看元数据 Leader 和各分区 Leader 是否恰好在同一节点。

## 3. 检查副本不足的分区

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --describe --topic "$topic" --under-replicated-partitions
```

健康时通常没有分区行。出现结果时，对比 `Replicas` 和 `Isr` 找出尚未同步的节点。

## 4. 推演故障

假设分区 0 的 Leader 是节点 1，生产者使用 `acks=all`。

| 情况 | 预期结果 |
| --- | --- |
| ISR 为 1、2、3 | 需要当前 ISR 全部确认 |
| 节点 3 退出 ISR | 1、2 仍能完成写入 |
| 节点 2 也退出 ISR | 同步副本不足，写入无法成功 |
| 节点 2 恢复并重新加入 ISR | 重新满足最小同步副本要求 |

如果先掉线的是分区 Leader，控制器可用且还有合格副本时，可以选举新 Leader。本环境的 Broker 和 Controller 共用节点，停掉两台还会导致控制器失去多数派。上表只推演副本条件，练习时保持三个节点运行。

---

上一课 [10 日志压缩与墓碑消息](10_日志压缩与墓碑消息.md) · [课程目录](README.md) · 下一课 [12 可靠投递与幂等性](12_可靠投递与幂等性.md)
