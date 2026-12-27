#!/bin/bash
# ============================================
# Kafka 常用命令 - 可靠投递与幂等性
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-payments

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 模拟调用方把同一事件提交两遍 ---
# event_id 用来识别同一次付款。两行即两次主动发送，即使开启幂等也会留下两条。
printf '%s\n' 'evt-7:paid' 'evt-7:paid' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync \
        --property parse.key=true --property key.separator=: \
        --producer-property acks=all --producer-property enable.idempotence=true

kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --partition 0 --offset earliest --max-messages 2 --timeout-ms 10000 \
    --property print.key=true --property print.offset=true

# --- 为什么 key 相同仍有两条？ ---
# 幂等生产者能识别客户端内部对同一批次的重试。再次调用 send 会产生新的记录。
# acks=0 不等确认，acks=1 等 Leader 确认，acks=all 等当前同步副本确认。
# 单副本环境即使使用 all 也只有一个数据副本。结合第 11 课理解故障边界。

# --- 推演消费方崩溃的时机 ---
# 先提交 offset，再更新余额：两步之间退出，重启后可能跳过这笔款项。
# 先更新余额，再提交 offset：两步之间退出，重启后可能重复入账。
#
# 实战：在同一数据库事务里登记 event_id（唯一约束）并更新余额。
# 仅首次登记成功时更新余额，重复事件跳过，数据库提交成功后再提交分区进度。
# 同一分区并发处理时，只能提交连续完成的位置，不能越过尚未处理完的记录。
