#!/bin/bash
# ============================================
# Kafka 常用命令 - 消费者组与再均衡
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-groups

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 2 --replication-factor 1

# --- 同一条消息，两个订阅者各读一次 ---
printf '%s\n' 'order-101:paid' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync

for group in learn-stock learn-mail; do
    echo "消费组 $group"
    kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
        --group "$group" --from-beginning --max-messages 1 --timeout-ms 20000 \
        --property print.partition=true --property print.offset=true
done
# 首次运行，两组都看到同一条付款事件，可以分别扣库存和发通知。
# --from-beginning 在没有可用提交位置时从头读，已有进度的组通常会接着读。

# --- 同组分工（选做，需要三个终端） ---
# 终端 A 和 B 各运行下面这条命令，保持运行。
# kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic learn-groups \
#     --group learn-workers --property print.partition=true
#
# 终端 C 查看成员和分区分配。
# kafka-consumer-groups.sh --bootstrap-server localhost:9092 --group learn-workers \
#     --describe --members --verbose
# 稳定后两个成员通常各拿一个分区。再加入第三个成员，会有一个成员分不到分区。
# 关闭其中一个正在工作的成员，等待再均衡，再观察 ASSIGNMENT。
# 如果业务线程异步处理消息，分区被撤销时还要处理未完成的任务和待提交的进度。
