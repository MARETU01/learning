#!/bin/bash
# ============================================
# Kafka 常用命令 - 连接与服务管理
# ============================================
set -euo pipefail
server=localhost:9092

# --- 启动单节点（在宿主机执行一次，详见 README） ---
# docker run -d --name kafka-learning -p 127.0.0.1:9092:9092 apache/kafka:4.1.1
# docker logs --tail 30 kafka-learning      # 启动过程，等待服务器就绪
# docker stop kafka-learning               # 停止，保留容器
# docker start kafka-learning              # 下次继续使用
# 容器内执行下方命令前，先 export PATH="/opt/kafka/bin:$PATH"

# --- 客户端与服务端 ---
# --version 只检查本地命令。--list 才会连接 Broker，新集群没有主题也能成功。
kafka-topics.sh --version
kafka-topics.sh --bootstrap-server "$server" --list

# --- KRaft 元数据 ---
# Broker 存放各分区的消息，Controller 管理集群元数据。这里一个进程兼任两者。
kafka-metadata-quorum.sh --bootstrap-server "$server" describe --status
# ClusterId 标识集群，LeaderId 是当前 Controller 的节点编号。
# CurrentVoters 列出有投票权的节点。单节点停止后没有其他节点接管。
# 这里的 HighWatermark 属于元数据日志，不能用来推算订单数量。

# --- 网络排查 ---
# kafka-broker-api-versions.sh --bootstrap-server "$server"
# bootstrap 地址只用于初次联系。能连上入口但后续超时，检查 Broker 公布的
# advertised.listeners 地址能否从客户端所在网络访问。容器里的 localhost 指容器自己。
