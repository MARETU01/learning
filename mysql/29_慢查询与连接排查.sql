-- ============================================================
-- MySQL 8.4  |  29  慢查询与连接排查
-- 接口变慢时，先查正在等待的会话还是先改索引？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 第一步：当前负载与上限。累计值要在两个采样点之间算差，避免把历史峰值当成现状。
SHOW GLOBAL STATUS WHERE Variable_name IN
    ('Threads_connected','Threads_running','Max_used_connections','Slow_queries');
SELECT @@max_connections,@@slow_query_log,@@long_query_time;

-- 第二步：看阻塞链，避免给正在等待锁的语句盲目加索引。
-- 下面需要相应权限，结果无等待时为空。等待消失后历史依赖关系也会消失。
-- SELECT requesting_engine_transaction_id,blocking_engine_transaction_id
-- FROM performance_schema.data_lock_waits;
-- SHOW FULL PROCESSLIST;  -- 只在受控终端检查，SQL 文本可能含业务数据。

-- 第三步：找总耗时高的语句模板。SUM_TIMER_WAIT 单位为皮秒。
-- SELECT digest_text,count_star,ROUND(sum_timer_wait/1000000000000,3) AS total_s,
--        sum_rows_examined,sum_rows_sent
-- FROM performance_schema.events_statements_summary_by_digest
-- WHERE schema_name='learn_mysql' ORDER BY sum_timer_wait DESC LIMIT 5;
-- 总耗时可能来自大量短调用。把次数、平均耗时、扫描行与返回行一起看。
-- 第四步：在练习数据上复现同样的过滤条件，用第 11 课的方法对比计划。
EXPLAIN SELECT id FROM orders WHERE customer_id=2 ORDER BY created_at DESC,id DESC LIMIT 1;
