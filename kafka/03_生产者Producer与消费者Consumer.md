# 03 生产者Producer与消费者Consumer

写入两条消息，再从相同位置读取两次，验证消费后消息是否还在。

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
topic=learn-hello
```

## 创建练习主题

```bash
kafka-topics.sh --bootstrap-server "$server" --command-config "$cfg" \
    --create --if-not-exists --topic "$topic" \
    --partitions 1 --replication-factor 3
```

## 1. 发送两条消息

```bash
printf '%s\n' 'hello kafka' '{"orderId":101,"status":"created"}' |
    kafka-console-producer.sh --bootstrap-server "$server" --command-config "$cfg" \
        --topic "$topic" --sync
```

生产者从标准输入逐行读取，JSON 在这里也是一行文本。`--sync` 让生产者等待每次发送完成，输入结束后退出。

## 2. 同一段命令复制执行两次

```bash
kafka-console-consumer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --partition 0 --offset earliest \
    --max-messages 2 --timeout-ms 10000 \
    --formatter-property print.partition=true --formatter-property print.offset=true
```

首次练习时，两次都应看到下面的内容。

```text
Partition:0  Offset:0  hello kafka
Partition:0  Offset:1  {"orderId":101,"status":"created"}
```

读取不会删除记录。`earliest` 每次从最早保留的位置开始，`--max-messages` 限制条数，`--timeout-ms` 限制无消息时的等待时间。再次执行第 1 步会追加数据，第 2 步仍读最早两条。第 05 课会定位到本轮新写入的数据。

## 选做 · 两个终端实时收发

在两个终端分别完成本课的「准备」。终端 A 先运行消费者，等它启动后再向终端 B 输入内容。

**终端 A**

```bash
kafka-console-consumer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --partition 0 --offset latest
```

**终端 B**

```bash
kafka-console-producer.sh --bootstrap-server "$server" --command-config "$cfg" \
    --topic "$topic" --sync
```

在 B 中输入 `hello again` 并回车，观察 A 的输出。B 按 Ctrl+D 结束输入，A 按 Ctrl+C 停止监听。

---

上一课 [02 主题Topic与分区Partition](02_主题Topic与分区Partition.md) · [课程目录](README.md) · 下一课 [04 消息Key与分区顺序](04_消息Key与分区顺序.md)
