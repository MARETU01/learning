#!/bin/bash
# ============================================
# Kafka 常用命令 - 主题Topic与分区Partition
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-topics

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 3 --replication-factor 1

# --- 查看主题结构 ---
# 一个 Topic 包含多条独立的追加日志，每条叫一个 Partition。
# --if-not-exists 让重复建主题的命令可以安全重跑，已有主题不会因此改配置。
kafka-topics.sh --bootstrap-server "$server" --describe --topic "$topic"
# 首行看 PartitionCount 和 ReplicationFactor，后面每行对应一个分区。
# Partition 0、1、2 各有自己的 Leader，单机上 Leader 列可能都是同一个编号。
# Replicas 是分配的副本，Isr 是当前跟得上 Leader 的副本集合。

# --- 空分区的位置 ---
kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest
# 新建空主题预期有 learn-topics:0:0 等三行，最后一列是下一条写入的位置。

# --- 扩分区（选做） ---
# kafka-topics.sh --bootstrap-server "$server" --alter --topic "$topic" --partitions 5
# 再 describe，确认新增编号 3、4。已有记录不会重新分布，普通扩分区操作无法缩回。
# 思考：按 key 的哈希值对分区数取模时，扩容后同一个 key 还一定去原分区吗？
# 若业务依赖同一订单的严格顺序，应提前规划分区数，或停写并排空旧数据再切换。
