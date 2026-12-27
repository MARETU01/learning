#!/bin/bash
# ============================================
# Kafka 常用命令 - 日志分段与保留策略
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-retention

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 按时间与容量保留日志 ---
# 每个分区的日志由多个 segment 组成。这里给练习主题设置一天和每分区 64 MiB。
# 只要达到其中任一清理条件，旧分段就可能被删除。清理与消费进度无关。
kafka-configs.sh --bootstrap-server "$server" --entity-type topics \
    --entity-name "$topic" --alter \
    --add-config 'cleanup.policy=delete,retention.ms=86400000,retention.bytes=67108864,segment.bytes=1048576'

# --- 查看覆盖的配置及副本在磁盘上的大小 ---
kafka-configs.sh --bootstrap-server "$server" --entity-type topics \
    --entity-name "$topic" --describe
kafka-log-dirs.sh --bootstrap-server "$server" --describe --topic-list "$topic"
# 分区名后缀 -0 表示分区 0。空主题的 size 通常为 0。
# segment.bytes 控制分段大小。清理周期、分段滚动和文件删除延迟都会影响实际保留时长。
# retention.ms 不能充当单条消息的精确定时器。

# --- 恢复继承 Broker 默认值（选做） ---
# kafka-configs.sh --bootstrap-server "$server" --entity-type topics --entity-name "$topic" \
#     --alter --delete-config cleanup.policy,retention.ms,retention.bytes,segment.bytes
# 练习：每天写入 10 GiB，保留 7 天，3 副本，按磁盘写入量粗估需 210 GiB。
# 容量规划还要考虑分区倾斜、索引、清理延迟和副本迁移期间的额外空间。
