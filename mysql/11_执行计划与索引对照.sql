-- ============================================================
-- MySQL 8.4  |  11  执行计划与索引对照
-- 同一个查询在一万行数据上，建索引前后各访问了多少行？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 小表全扫可能更快。临时构造一万条访问记录，每名顾客恰好十条。
CREATE TEMPORARY TABLE demo_visits (
    id INTEGER PRIMARY KEY, uid INTEGER NOT NULL, note VARCHAR(100) NOT NULL
);
INSERT INTO demo_visits
WITH RECURSIVE nums(n) AS (SELECT 0 UNION ALL SELECT n+1 FROM nums WHERE n<99)
SELECT a.n*100+b.n,MOD(a.n*100+b.n,1000),REPEAT('x',80)
FROM nums a CROSS JOIN nums b;

-- 第一次没有 uid 索引。关注扫描节点和是否需要排序，先记下估算行数与实际行数。
-- 一次实测沿主键倒序检查 2958 行，建索引后只取 3 行。计划由优化器选择，环境不同可能变化。
EXPLAIN ANALYZE
SELECT id FROM demo_visits WHERE uid=42 ORDER BY id DESC LIMIT 3;

-- 等值过滤列在前，排序列在后。索引可以反向扫描，找到三条后提前停止。
CREATE INDEX ix_visits ON demo_visits(uid,id);
EXPLAIN ANALYZE
SELECT id FROM demo_visits WHERE uid=42 ORDER BY id DESC LIMIT 3;
SELECT id FROM demo_visits WHERE uid=42 ORDER BY id DESC LIMIT 3; -- 9042、8042、7042
-- 看 Table scan、Index lookup、Covering index 等字样，再比较实际读取的 rows。
-- actual rows 常为每轮平均值，结合 loops 才能估计总工作量。ANALYZE 会真的执行查询。
-- 练习：将等值改为 uid>=1 并选择 note 列。返回近乎整张表时，索引还有优势吗？
DROP TEMPORARY TABLE demo_visits;
