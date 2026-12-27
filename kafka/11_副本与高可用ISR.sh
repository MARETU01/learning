#!/bin/bash
# ============================================
# Kafka 常用命令 - 副本与高可用ISR
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-replicas

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 2 --replication-factor 1

# --- 先看分区，再看元数据选举 ---
kafka-topics.sh --bootstrap-server "$server" --describe --topic "$topic"
kafka-metadata-quorum.sh --bootstrap-server "$server" describe --replication
# 第一条命令显示数据副本，每个分区都有自己的 Leader，Follower 向它拉取数据。
# 第二条命令显示元数据副本。它们通过多数派选举 Controller，管理分区分配等信息。
# 单机能观察两种角色，但无法演示一台 Broker 宕机后由另一台接管。

# --- 假设有三个 Broker，手推一次故障 ---
# 分区 0：Leader=1，Replicas=1,2,3，Isr=1,2,3。生产者 acks=all，min.insync.replicas=2。
# 1. 三个同步副本都健康时，写入需当前 ISR 全部确认。
# 2. 节点 3 掉线并退出 ISR，剩下 1、2 仍能完成写入。
# 3. 节点 2 也退出 ISR，只有节点 1 时，写入会因同步副本不足而失败。
# 4. 节点 2 恢复并追上日志，重新加入 ISR 后可继续满足最小副本要求。
# 若先掉的是 Leader，在控制器可用且还有合格副本时，可以选举新 Leader。

# --- 仅供三节点实验集群参考 ---
# kafka-topics.sh --bootstrap-server localhost:9092 --create --topic learn-ha \
#     --partitions 3 --replication-factor 3 --config min.insync.replicas=2
# kafka-topics.sh --bootstrap-server localhost:9092 --describe --under-replicated-partitions
# 观察 Isr 与 Replicas 的差集。切勿直接在单副本练习主题上把最小同步副本改成 2。
