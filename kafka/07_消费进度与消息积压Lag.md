# 07 消费进度与消息积压Lag

写入三条消息，先读一条，再读两条，观察 Lag 从 2 降到 0。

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
topic=learn-lag
group=learn-lag-reader
```

## 创建练习主题

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --create --if-not-exists --topic "$topic" \
    --partitions 1 --replication-factor 3
```

## 1. 制造积压

```bash
printf '%s\n' a b c |
    kafka-console-producer.sh --bootstrap-server "$server" --command-config "$cfg" \
        --topic "$topic" --sync
```

## 2. 只读第一条，查看进度

```bash
kafka-console-consumer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --group "$group" --from-beginning \
    --max-messages 1 --timeout-ms 20000 \
    --command-property enable.auto.commit=true --command-property max.poll.records=1
kafka-consumer-groups.sh --bootstrap-server "$server" --command-config "$cfg" \
    --group "$group" --describe
```

`max.poll.records=1` 限制每次 poll 最多返回一条。消费者正常关闭时会提交进度，随后查询提示没有活跃成员是正常现象。

## 3. 接着读剩余两条，再查一次

```bash
kafka-console-consumer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --group "$group" --from-beginning \
    --max-messages 2 --timeout-ms 20000 \
    --command-property enable.auto.commit=true --command-property max.poll.records=1
kafka-consumer-groups.sh --bootstrap-server "$server" --command-config "$cfg" \
    --group "$group" --describe
```

首次运行时对照下面的数值。

| 已读消息 | CURRENT-OFFSET | LOG-END-OFFSET | LAG |
| --- | ---: | ---: | ---: |
| a | 1 | 3 | 2 |
| a、b、c | 3 | 3 | 0 |

`CURRENT-OFFSET` 是下次要读的位置。这里的 Lag 等于日志末尾减去已提交位置。即使 Lag 为 0，也不能证明数据库操作成功。

## 积压多久能消化

每秒写入 800 条、实际处理 1000 条，每秒净消化 200 条。积压 6000 条大约需要 30 秒。

- 只有一个分区持续增长时，检查热点 key 和对应成员的下游请求耗时。
- 所有分区都持续增长时，对比写入速率、消费速率、可用分区数和数据库吞吐量。

---

上一课 [06 消费者组与再均衡](06_消费者组与再均衡.md) · [课程目录](README.md) · 下一课 [08 重置位点与消息回放](08_重置位点与消息回放.md)
