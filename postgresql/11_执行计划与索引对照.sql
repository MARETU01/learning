-- ============================================================
-- PostgreSQL 17  |  11  执行计划与索引对照
-- 同一个查询在一万行数据上，建索引前后各访问了多少行？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 小表全扫可能更快。临时构造一万条访问记录，每名顾客恰好十条。
CREATE TEMPORARY TABLE demo_visits (
    id INTEGER PRIMARY KEY, uid INTEGER NOT NULL, note VARCHAR(100) NOT NULL
);
INSERT INTO demo_visits
SELECT n,n%1000,repeat('x',80) FROM generate_series(1,10000) AS g(n);
ANALYZE demo_visits;

-- 第一次没有 uid 索引。关注扫描节点和是否需要排序，先记下估算行数与实际行数。
-- 一次实测倒序扫描主键，过滤 2956 行才得到 3 行。建索引后直接找到 3 行。计划可能变化。
EXPLAIN (ANALYZE, BUFFERS)
SELECT id FROM demo_visits WHERE uid=42 ORDER BY id DESC LIMIT 3;

-- 等值过滤列在前，排序列在后。索引可以反向扫描，找到三条后提前停止。
CREATE INDEX ix_visits ON demo_visits(uid,id);
ANALYZE demo_visits;
EXPLAIN (ANALYZE, BUFFERS)
SELECT id FROM demo_visits WHERE uid=42 ORDER BY id DESC LIMIT 3;
SELECT id FROM demo_visits WHERE uid=42 ORDER BY id DESC LIMIT 3; -- 9042、8042、7042
-- 注意 Seq Scan、Bitmap、Index Only Scan 的差异。即便是 Index Only Scan，也要看 Heap Fetches。
-- actual rows 常为每轮平均值，结合 loops 才能估计总工作量。ANALYZE 会真的执行查询。
-- 练习：将等值改为 uid>=1 并选择 note 列。返回近乎整张表时，索引还有优势吗？
DROP TABLE demo_visits;
