# 05 偏移量Offset与定点读取

读取本轮写入的第二条消息，即使主题里已经有旧数据也能复现。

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
topic=learn-offsets
```

## 创建练习主题

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --create --if-not-exists --topic "$topic" \
    --partitions 1 --replication-factor 3
```

## 1. 记录写入前的位置

```bash
before=$(kafka-get-offsets.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --time latest)
start=$(echo "$before" | cut -d: -f3)
echo "$before"
```

确认输出形如 `learn-offsets:0:0`，最后一列就是 `start`。本课只有一个分区，操作期间不要让其他生产者往该主题写入。

## 2. 依次发送三条消息

```bash
printf '%s\n' first second third |
    kafka-console-producer.sh --bootstrap-server "$server" --command-config "$cfg" \
        --topic "$topic" --sync
```

## 3. 跳过第一条，只读一条

```bash
kafka-console-consumer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --partition 0 --offset "$((start + 1))" \
    --max-messages 1 --timeout-ms 10000 \
    --formatter-property print.offset=true --formatter-property print.timestamp=true
```

应看到 `second`。这次手动指定分区和位置，不会改变第 06 课的消费组进度。

## 4. 查看可读范围

```bash
kafka-get-offsets.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --time earliest
kafka-get-offsets.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --time latest
```

首次运行时起点为 0，末尾为 3，最后一条记录的 offset 是 2。日志清理后起点可能大于 0，压缩后中间可能有空洞。位置之差不一定等于记录条数。

---

上一课 [04 消息Key与分区顺序](04_消息Key与分区顺序.md) · [课程目录](README.md) · 下一课 [06 消费者组与再均衡](06_消费者组与再均衡.md)
