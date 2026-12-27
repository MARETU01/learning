#!/bin/bash
# ============================================
# Kafka 常用命令 - 消息Key与分区顺序
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-orders

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 3 --replication-factor 1

# --- 订单号作 key，状态作 value ---
# 分隔符只用于命令行解析，真正存储的是独立的 key 和 value。
printf '%s\n' 'A101:created' 'B202:created' 'A101:paid' 'A101:shipped' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" \
        --property parse.key=true --property key.separator=:

# --- 看分区号、偏移量和订单号 ---
kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --group learn-orders-reader --from-beginning --max-messages 4 --timeout-ms 15000 \
    --property print.key=true --property print.partition=true --property print.offset=true

# 首次运行，A101 的三条状态在同一分区，offset 递增。B202 可能也在这个分区。
# 两个分区之间没有统一的 offset，不能靠它还原所有订单的先后关系。
# 正常退出后组会保存进度，重跑时接着读。下面能看到各分区累计写到了哪里。
kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest

# --- 练习 ---
# 将 A101 换成每条消息唯一的事件 ID。这样有利于分散写入，却可能打乱订单状态顺序。
# 反过来，如果所有消息都用相同的店铺编号，增加分区也无法分散这家店的流量。
