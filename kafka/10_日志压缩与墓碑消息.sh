#!/bin/bash
# ============================================
# Kafka 常用命令 - 日志压缩与墓碑消息
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-profiles

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1 \
    --config cleanup.policy=compact

# --- 同一个用户更新两次资料，另一个用户注销 ---
# compact 按 key 保留最新状态。null.marker 让读取器把指定文本转换为真正的 null。
printf '%s\n' 'u1:basic' 'u2:basic' 'u1:pro' 'u2:DELETE' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" \
        --property parse.key=true --property key.separator=: --property null.marker=DELETE

# --- 读取最新一轮数据 ---
end=$(kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest)
last=$(echo "$end" | cut -d: -f3)
kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --partition 0 --offset "$((last - 4))" --max-messages 4 --timeout-ms 10000 \
    --property print.offset=true --property print.key=true --property null.literal=DELETED

# --- 用本地 Map 思考如何恢复用户表 ---
# 依次更新 u1、u2，再更新 u1，最后移除 u2。剩下 u1=pro。
# u2 的最后一条是墓碑消息。空字符串或普通文本 "null" 都不能替代 null 值。
# 新写入的数据通常还能看到旧版本。后台清理器异步合并已滚动的分段，保留原 offset。
# 墓碑也可能在保留期后被清掉，长期离线的缓存要考虑清空后重建。
# 如果需要完整的变更历史，应另存事件流水。第 15 课的批次压缩只影响编码体积。
