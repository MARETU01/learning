#!/bin/bash
# ============================================
# Kafka 常用命令 - 失败重试与死信队列
# ============================================
set -euo pipefail
server=localhost:9092
topic=learn-validation

kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$topic" --partitions 1 --replication-factor 1

# --- 场景：订单金额必须是正整数（单位分） ---
# 模拟业务消费者校验失败，将错误原因、原始值和来源位置一起写入死信主题。
dlq=learn-validation-dlq
kafka-topics.sh --bootstrap-server "$server" --create --if-not-exists \
    --topic "$dlq" --partitions 1 --replication-factor 1

end=$(kafka-get-offsets.sh --bootstrap-server "$server" --topic "$topic" --time latest)
offset=$(echo "$end" | cut -d: -f3)
printf '%s\n' 'order-9:-50' |
    kafka-console-producer.sh --bootstrap-server "$server" --topic "$topic" --sync
record=$(kafka-console-consumer.sh --bootstrap-server "$server" --topic "$topic" \
    --partition 0 --offset "$offset" --max-messages 1 --timeout-ms 10000)
amount=$(echo "$record" | cut -d: -f2)

# --- 明确的格式错误，重试也不会变好 ---
if [[ "$amount" =~ ^[1-9][0-9]*$ ]]; then
    echo "金额合法，继续处理 $record"
else
    printf 'source=%s partition=0 offset=%s reason=invalid_amount raw=%s\n' \
        "$topic" "$offset" "$record" |
        kafka-console-producer.sh --bootstrap-server "$server" --topic "$dlq" --sync
    kafka-console-consumer.sh --bootstrap-server "$server" --topic "$dlq" \
        --partition 0 --offset earliest --max-messages 1 --timeout-ms 10000
fi
# 预期看到 invalid_amount 和原始值。这里查看最早一条死信，重复运行时留意 offset。
# 练习：把 -50 改成 50，合法分支应打印订单，不再增加死信。

# --- 如果失败原因是下游超时 ---
# 1. 对可恢复错误做有限重试，例如等待 1、2、4 秒，避免持续打满下游。
# 2. 超出次数再转到死信主题。确认写入成功再提交原进度，避免转发失败却跳过消息。
# 3. 用来源主题、分区、offset 去重，修复后按业务顺序回放，保留处理记录。
# 本例手动指定分区，没有组提交逻辑。死信路由需要应用实现，Broker 不会自动转发。
