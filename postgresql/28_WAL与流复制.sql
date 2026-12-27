-- ============================================================
-- PostgreSQL 17  |  28  WAL与流复制
-- 怎样区分日志生成、网络传输、落盘和回放这几个阶段？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- LSN 是 WAL 中的位置。在备库避免直接调用仅主库可用的位置函数。
SELECT pg_is_in_recovery() AS standby,current_setting('wal_level') AS wal_level;
SELECT CASE WHEN NOT pg_is_in_recovery() THEN pg_current_wal_lsn() END AS primary_lsn,
       pg_last_wal_receive_lsn() AS received,pg_last_wal_replay_lsn() AS replayed;
-- 独立实例通常只有 primary_lsn 有值。下面的视图在没有下游副本时返回零行。
SELECT application_name,state,sync_state,sent_lsn,write_lsn,flush_lsn,replay_lsn,
       pg_wal_lsn_diff(sent_lsn,replay_lsn) AS sent_not_replayed_bytes
FROM pg_stat_replication;
-- sent 表示已发送，write 表示对端写入，flush 表示刷盘，replay 表示已回放。
-- 字节差不是时间差。业务低峰中最后一次回放距现在很久，也可能只是没有新事务。

-- 复制槽可保留消费者仍需要的 WAL。离线过久要关注磁盘和保留上限。
SELECT slot_name,slot_type,active,restart_lsn,wal_status FROM pg_replication_slots;
-- 物理流复制按 WAL 恢复实例状态，逻辑复制可按发布订阅选表，DDL 和序列需要另作规划。
-- 练习：如果 flush 已接近 sent 而 replay 持续落后，优先检查备库回放、长查询冲突和 I/O。
-- 备份与复制解决的问题不同。恢复到误操作前需要基础备份和覆盖目标时刻的可用 WAL。
