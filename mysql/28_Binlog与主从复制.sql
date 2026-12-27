-- ============================================================
-- MySQL 8.4  |  28  Binlog与主从复制
-- 怎样区分日志生成、网络传输、落盘和回放这几个阶段？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 观察当前实例，不要求配置副本。server_id 用于区分复制拓扑中的服务器。
SELECT @@server_id,@@log_bin,@@binlog_format,@@gtid_mode,@@binlog_expire_logs_seconds;
-- 诊断命令需要适当的权限。MySQL 8.4 中查看源端位置使用下列语句。
-- SHOW BINARY LOG STATUS;
-- SHOW BINARY LOGS;
-- 在副本执行 SHOW REPLICA STATUS，按连接、接收、执行三个方向排查。
-- 1. Replica_IO_Running 与 Last_IO_Error 反映连接源端、读取日志的状态。
-- 2. Replica_SQL_Running 与 Last_SQL_Error 反映应用 relay log 的状态。
-- 3. 比较 Retrieved_Gtid_Set 和 Executed_Gtid_Set，区分已接收和已执行的事务。
-- Seconds_Behind_Source 为 NULL 或 0 都不足以单独证明副本与源端一致。

-- 有 performance_schema 查询权限时观察多线程回放情况：
-- SELECT channel_name,worker_id,service_state,last_error_number,last_error_message
-- FROM performance_schema.replication_applier_status_by_worker;
-- 读写分离练习：付款刚提交就读副本，可能看到 pending。要求读己之写时，可暂读源端，
-- 或在开启 GTID 的拓扑等待目标事务回放并设置超时与回退路径。
-- 复制也会传播误操作。恢复已删除数据仍要依靠历史备份和连续的变更日志。
