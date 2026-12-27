#!/bin/bash
# ============================================
# Kafka 常用命令 - 重置位点与消息回放
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-replay

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

group=learn-replay-reader

# --- 建立已提交的进度 ---
printf '%s\n' created paid |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync
kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --group "$group" --from-beginning --max-messages 2 --timeout-ms 20000 \
    --consumer-property enable.auto.commit=true
kafka-consumer-groups.sh --bootstrap-server "$server" --group "$group" --describe

# --- 演练回退一条，不执行修改 ---
# 等该组所有消费者退出。观察 NEW-OFFSET，首次运行应从 2 回退到 1。
kafka-consumer-groups.sh --bootstrap-server "$server" --group "$group" \
    --topic "$topic" --reset-offsets --shift-by -1 --dry-run

# --- 选做：在练习组中执行，紧接着验证（同一 Bash 中先设置变量） ---
# server=localhost:9092
# topic=learn-replay
# group=learn-replay-reader
# kafka-consumer-groups.sh --bootstrap-server "$server" --group "$group" \
#     --topic "$topic" --reset-offsets --shift-by -1 --execute
# kafka-console-consumer.sh --bootstrap-server "$server" --group "$group" \
#     --topic "$topic" --max-messages 1 --timeout-ms 10000
# 预期再次看到 paid。回退会触发重复处理，不能撤销已经完成的付款或通知。
#
# --to-earliest 回到最早仍保留的位置，--to-latest 跳过现存积压。
# --to-offset 42 定位到指定位置。多分区时要逐分区核对，避免误跳过消息。
# 只想查数据时优先使用第 05 课的定点读取，保留原组的提交位置。
