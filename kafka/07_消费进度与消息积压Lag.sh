#!/bin/bash
# ============================================
# Kafka 常用命令 - 消费进度与消息积压Lag
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-lag

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

group=learn-lag-reader

# --- 人为制造积压 ---
# 每次写入三条。限制一次 poll 只返回一条，便于看到分步提交的效果。
printf '%s\n' a b c |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync

for count in 1 2; do
    kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
        --group "$group" --from-beginning --max-messages "$count" --timeout-ms 20000 \
        --consumer-property enable.auto.commit=true --consumer-property max.poll.records=1
    kafka-consumer-groups.sh --bootstrap-server "$server" --group "$group" --describe
done

# --- 对照输出（首次运行，正常关闭消费者时会提交进度） ---
# 读完 a     CURRENT-OFFSET=1   LOG-END-OFFSET=3   LAG=2
# 读完 b、c  CURRENT-OFFSET=3   LOG-END-OFFSET=3   LAG=0
# CURRENT-OFFSET 是下次要读的位置。退出后提示没有活跃成员是正常现象。
# Lag 反映已提交位置与日志末尾的距离，无法证明数据库操作成功。

# --- 判断积压能否消化 ---
# 生产速率每秒 800 条，实际处理速率每秒 1000 条，积压 6000 条需约 30 秒消化。
# 若仅某个分区持续增长，先检查热点 key 和该成员的下游请求耗时。
# 若所有分区持续增长，对比写入速率、消费速率、可用分区数和数据库吞吐量。
