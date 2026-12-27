#!/bin/bash
# ============================================
# Kafka 常用命令 - 实战_爬虫数据清洗与统计
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-crawler

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 场景：爬虫采集商品价格，存储和统计分别订阅 ---
# 对照仓库 web_crawler_learning/ 的采集脚本。这里模拟输入，无需访问网站或数据库。
# 每行格式为 商品ID:事件ID,价格（分）。ev2 模拟一次重复投递。
printf '%s\n' 'p1:ev1,990' 'p2:ev2,1200' 'p2:ev2,1200' 'p1:ev3,950' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" \
        --property parse.key=true --property key.separator=: --sync

# --- 两组各读四条，先根据事件 ID 去重 ---
# 第一组用内存表模拟按商品 ID 更新最新价格，第二组统计有效采样次数和均价。
for group in learn-crawler-store learn-crawler-stats; do
    kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
        --group "$group" --from-beginning --max-messages 4 --timeout-ms 20000 \
        --property print.key=true --property key.separator=, |
    awk -F, -v group="$group" '
        !seen[$2]++ {
            latest[$1] = $3
            total += $3
            count++
        }
        END {
            if (count == 0) exit 1
            if (group == "learn-crawler-store") {
                for (id in latest) print id, latest[id]
            } else {
                printf "samples=%d average=%.2f\n", count, total / count
            }
        }'
done

# --- 核对结果 ---
# 最新价格：p1 950、p2 1200（输出顺序不限）。统计：samples=3 average=1046.67。
# 按商品 ID 去重会丢掉 ev3。只按事件 ID 做分区，又可能打乱同一商品的更新顺序。
# 试着去掉 !seen[$2]++ 这个条件，重复采样会怎样影响均价？

# --- 从练习迁移到真实爬虫 ---
# 1. 生产端统一字段、单位和事件 ID。重试同一次采集时保留 ID，重新采集分配新 ID。
# 2. 入库端在数据库保存去重记录，用采集时间或版本号阻止旧价格覆盖新价格。
# 3. 本例 awk 的去重集合只在一次进程中有效，控制台消费者也不会等待下游落库。
#    真实消费者应在数据库事务完成后提交进度，坏数据可按第 14 课单独处理。
# 4. 每个消费组独立监控积压。统计服务停机时，入库仍能继续。
