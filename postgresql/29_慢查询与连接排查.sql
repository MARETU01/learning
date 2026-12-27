-- ============================================================
-- PostgreSQL 17  |  29  慢查询与连接排查
-- 接口变慢时，先查正在等待的会话还是先改索引？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 第一步：按会话状态分组。idle in transaction 可能持锁，也可能保留旧快照。
SELECT state,wait_event_type,count(*) FROM pg_stat_activity
WHERE datname=current_database() AND backend_type='client backend'
GROUP BY state,wait_event_type ORDER BY state;
-- 查最早开始的事务，区分事务年龄和当前语句运行时间。
SELECT pid,state,clock_timestamp()-xact_start AS transaction_age,
       clock_timestamp()-query_start AS since_query_start,pg_blocking_pids(pid) AS blockers
FROM pg_stat_activity WHERE datname=current_database() AND xact_start IS NOT NULL
ORDER BY xact_start LIMIT 10;

-- 第二步：哪些表常被扫描？这些是累计计数，表小、返回比例高时顺序扫描很正常。
SELECT relname,seq_scan,idx_scan,n_live_tup,last_analyze,last_autoanalyze
FROM pg_stat_user_tables WHERE schemaname='learn_shop' ORDER BY relname;

-- 第三步：查看代表性请求的估算、真实行数和缓冲区使用，再判断是否需要改索引。
EXPLAIN (ANALYZE,BUFFERS) SELECT id FROM orders
WHERE customer_id=2 ORDER BY created_at DESC,id DESC LIMIT 1;
-- 若服务器已启用 pg_stat_statements，可比较 total_exec_time、calls、mean_exec_time。
-- 先判断时间花在等待还是计算。需要取消查询时必须先核实会话归属和事务影响。
