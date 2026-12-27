-- ============================================================
-- PostgreSQL 17  |  20  时间分区与分区裁剪
-- 跨月数据写入哪一个分区，查询时能跳过无关月份吗？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 分区属于同一逻辑表，按创建日期路由。本例把日期包含在主键中。
-- (d,id) 的唯一性允许不同日期重用相同 id，全局订单号仍需单独设计。
BEGIN;
CREATE TABLE demo_events (d DATE NOT NULL,id INT NOT NULL,PRIMARY KEY(d,id)) PARTITION BY RANGE(d);
CREATE TABLE demo_events_jan PARTITION OF demo_events
    FOR VALUES FROM ('2026-01-01') TO ('2026-02-01');
CREATE TABLE demo_events_feb PARTITION OF demo_events
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');
CREATE TABLE demo_events_rest PARTITION OF demo_events DEFAULT;
INSERT INTO demo_events SELECT CAST(created_at AS DATE),id FROM orders;
SELECT tableoid::regclass AS partition_name,count(*) FROM demo_events GROUP BY 1 ORDER BY 1;
EXPLAIN (COSTS OFF)
SELECT id FROM demo_events WHERE d>='2026-02-01' AND d<'2026-03-01';
-- 一月 4 条、二月 2 条。检查计划中出现的子表，二月查询只需访问二月分区。
-- 裁剪决定访问哪些分区。单个大分区内部仍可能需要索引。
-- 练习：比较仅按 id 过滤时的计划。日常运维还应监控未来分区是否准备好。
ROLLBACK;
