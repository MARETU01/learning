#!/bin/bash
# ============================================
# Kafka 常用命令 - 生产者Producer与消费者Consumer
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-hello

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 写入两行，每行是一条消息 ---
# 生产者从标准输入读取，输入结束后退出。JSON 在这里也是一行普通文本。
printf '%s\n' 'hello kafka' '{"orderId":101,"status":"created"}' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync

# --- 读两次，观察消息是否还在 ---
for pass in 1 2; do
    echo "第 $pass 次读取"
    kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
        --partition 0 --offset earliest --max-messages 2 --timeout-ms 10000 \
        --property print.partition=true --property print.offset=true
done
# 首次运行，两轮都能读到 offset 0 和 1。读取不会删除记录。
# 重跑会再追加两条，但 earliest 仍从最早保留的位置开始。第 05 课练习精确定位。
# --max-messages 限制条数，--timeout-ms 避免没有新消息时一直等待。

# --- 交互练习（两个终端） ---
# A 先启动消费者，等待分区分配完成，再在 B 中逐行输入消息。
# kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic learn-hello
# kafka-console-producer.sh --bootstrap-server localhost:9092 --topic learn-hello
# B 按 Ctrl+D 结束输入，A 按 Ctrl+C 停止监听。
