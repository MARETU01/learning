#!/bin/bash
# ============================================
# Kafka 常用命令 - 偏移量Offset与定点读取
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-offsets

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 查询写入前的末尾位置 ---
# 输出格式为 topic:partition:offset。这里只有一个分区，取最后一个字段。
before=$(kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest)
start=$(echo "$before" | cut -d: -f3)
printf '%s\n' first second third |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync

# --- 跳过本次第一条，只读第二条 ---
kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --partition 0 --offset "$((start + 1))" --max-messages 1 --timeout-ms 10000 \
    --property print.offset=true --property print.timestamp=true
# 预期看到 second。假设本次没有其他写入者，重跑仍能定位到本轮的 second。

# --- 查看当前可读范围 ---
kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time earliest
kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest
# 首次运行最早为 0，末尾为 3，最后一条记录的 offset 是 2。
# 日志清理后起点可能大于 0，压缩后中间可能有空洞，位置之差不一定等于记录数。
# 手动指定分区和位置适合排查单条数据，不会改变第 06 课中业务组的消费进度。
