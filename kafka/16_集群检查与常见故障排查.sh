#!/bin/bash
# ============================================
# Kafka 常用命令 - 集群检查与常见故障排查
# ============================================
set -euo pipefail
server=localhost:9092

# --- 第一步：客户端能否取得集群信息？ ---
kafka-metadata-quorum.sh --bootstrap-server "$server" describe --status
kafka-topics.sh --bootstrap-server "$server" --list
# 连接被拒绝：确认服务是否启动、端口映射、客户端所在网络。查看第 01 课。
# 能列主题但读写超时：检查 Broker 公布的地址、目标分区 Leader 和客户端权限。

# --- 第二步：是整个主题不可用，还是部分副本落后？ ---
kafka-topics.sh --bootstrap-server "$server" --describe --unavailable-partitions
kafka-topics.sh --bootstrap-server "$server" --describe --under-replicated-partitions
# 健康的练习集群这两项通常没有分区输出。
# 第一项找没有可用 Leader 的分区。第二项找同步副本数量未达预期的分区。
# NotEnoughReplicas 时还要比较实际 ISR 与 min.insync.replicas，见第 11 课。

# --- 第三步：查组、分区与进度 ---
kafka-consumer-groups.sh --bootstrap-server "$server" --list
# 跑过第 07 课后，执行下面两条命令对照。
# kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group learn-lag-reader
# kafka-get-offsets.sh --bootstrap-server localhost:9092 --topic learn-lag --time latest
# 日志末尾不动：检查生产者发送结果、集群地址、主题拼写。
# 末尾动、提交位置不动：检查成员分配、处理异常、下游耗时、是否漏提交。
# 提交位置动、业务无结果：核对反序列化逻辑，以及是否过早提交或吞掉异常。
# 同一批反复出现：检查进度提交和再均衡日志，评估两次 poll 的间隔是否过长。
# 数据已过期：先查 earliest，再决定是否从备份补数。重置 offset 无法恢复已删除记录。
