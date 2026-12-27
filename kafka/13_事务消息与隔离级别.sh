#!/bin/bash
# ============================================
# Kafka 常用命令 - 事务消息与隔离级别
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-transactions

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 通过自带的生产工具提交一小批事务消息 ---
# 固定 transactional.id 用于识别同一逻辑生产者。不要并行运行两份本课脚本，
# 否则后启动的实例会使旧实例失去写入资格（fencing）。
kafka-producer-perf-test.sh --topic "$topic" --num-records 3 --throughput 10 \
    --payload-monotonic --transactional-id learn-tx-writer --transaction-duration-ms 5000 \
    --producer-props bootstrap.servers="$server" acks=all

# --- 确认事务状态，读取已提交的数据 ---
kafka-transactions.sh --bootstrap-server "$server" describe --transactional-id learn-tx-writer
kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --partition 0 --offset earliest --max-messages 3 --timeout-ms 10000 \
    --consumer-property isolation.level=read_committed --property print.offset=true
kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest
# 看事务状态是否为 CompleteCommit。消费者能读到三条业务数据。
# 事务控制记录也占用 offset，日志末尾位置可能比收到的业务数据条数大。

# --- 如果生产者中止事务会怎样？ ---
# read_uncommitted 可以读到中止事务的数据。read_committed 跳过中止的事务，
# 遇到尚未结束的事务时，只能读到该分区的稳定位置。普通非事务数据仍可读取。
#
# 消费、转换、再写 Kafka 时，可在同一个事务内完成下面四步：
# beginTransaction -> send(输出) -> sendOffsetsToTransaction(输入进度) -> commitTransaction
# 失败时中止事务并重新定位输入进度。外部 MySQL 写入不属于这个 Kafka 事务。
# 若自建单节点卡在初始化，检查 transaction.state.log.replication.factor 和
# transaction.state.log.min.isr 是否都适用于单节点（本地练习取 1）。
