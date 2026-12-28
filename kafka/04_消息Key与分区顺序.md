# 04 消息Key与分区顺序

用订单号作 key，检查同一订单的多次状态变更是否落在同一分区。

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
topic=learn-orders
group=learn-orders-reader
```

## 创建练习主题

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --create --if-not-exists --topic "$topic" \
    --partitions 3 --replication-factor 3
```

## 1. 交错写入两个订单

```bash
printf '%s\n' 'A101:created' 'B202:created' 'A101:paid' 'A101:shipped' |
    kafka-console-producer.sh --bootstrap-server "$server" --command-config "$cfg" \
        --topic "$topic" --sync \
        --reader-property parse.key=true --reader-property key.separator=:
```

冒号只用于命令行解析。Kafka 中的 key 和 value 是两个独立字段。

## 2. 同时打印分区、位点和 key

```bash
kafka-console-consumer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --group "$group" --from-beginning \
    --max-messages 4 --timeout-ms 20000 --command-property enable.auto.commit=true \
    --formatter-property print.key=true --formatter-property print.partition=true \
    --formatter-property print.offset=true
```

找到 `A101` 的三行，检查分区号是否一致，offset 是否递增，状态是否依次为 `created → paid → shipped`。`B202` 可能落在同一分区，也可能落在其他分区。不同分区的 offset 不能用来还原所有订单的先后顺序。

## 3. 比较各分区的末尾位置

```bash
kafka-get-offsets.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --time latest
```

消费者正常退出并提交进度后，重跑会接着读。试着把 key 换成每条消息唯一的事件 ID，观察分布和顺序。反过来，如果所有消息都使用同一家店铺的编号，增加分区也无法分散这家店的流量。

---

上一课 [03 生产者Producer与消费者Consumer](03_生产者Producer与消费者Consumer.md) · [课程目录](README.md) · 下一课 [05 偏移量Offset与定点读取](05_偏移量Offset与定点读取.md)
