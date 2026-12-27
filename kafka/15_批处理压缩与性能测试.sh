#!/bin/bash
# ============================================
# Kafka 常用命令 - 批处理压缩与性能测试
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-perf

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 限量实验：两轮各 1000 条，每条 256 字节 ---
# 两组保持消息大小、条数和发送速率上限相同，只改变压缩方式。
for codec in none gzip; do
    echo "compression.type=$codec"
    kafka-producer-perf-test.sh --topic "$topic" --num-records 1000 \
        --record-size 256 --throughput 500 \
        --producer-props bootstrap.servers="$server" acks=all \
        compression.type="$codec" batch.size=16384 linger.ms=10
done

# --- 怎么看结果 ---
# records/sec 是每秒写入条数，这里有主动限速。avg latency 是平均延迟。
# 99th 表示约 99% 的记录延迟不超过这个值，适合观察少数很慢的请求。
# 一轮仅几秒，JVM 预热和首次请求占比很大，不能据此决定生产环境配置。
kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest
# 首次成功运行末尾应为 2000。若不是，检查工具输出中有无请求错误。

# --- 练习：每次只改一个变量 ---
# batch.size 以字节计，生产者按分区组批。增大它会提高单个批次的容量。
# linger.ms 控制在批次未满时为收集更多消息而等待的时间，试试 0 和 50。
# compression.type 按批次压缩，能节省多少网络和磁盘取决于数据重复程度。
# 比较磁盘大小时应让两种编码分别写入新主题，用第 09 课的 log-dirs 查 size。
# 如果消费端落库才是瓶颈，单纯提高生产吞吐会使第 07 课的 Lag 增长更快。
