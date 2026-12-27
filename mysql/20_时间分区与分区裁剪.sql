-- ============================================================
-- MySQL 8.4  |  20  时间分区与分区裁剪
-- 跨月数据写入哪一个分区，查询时能跳过无关月份吗？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 分区属于同一逻辑表，按创建日期路由。本例把日期包含在主键中。
-- (d,id) 的唯一性允许不同日期重用相同 id，全局订单号仍需单独设计。
CREATE TABLE demo_events (d DATE NOT NULL,id INT NOT NULL,PRIMARY KEY(d,id))
PARTITION BY RANGE COLUMNS(d) (
    PARTITION p_before VALUES LESS THAN ('2026-01-01'),
    PARTITION p_jan VALUES LESS THAN ('2026-02-01'),
    PARTITION p_feb VALUES LESS THAN ('2026-03-01'),
    PARTITION p_future VALUES LESS THAN (MAXVALUE)
);
INSERT INTO demo_events SELECT CAST(created_at AS DATE),id FROM orders;
SELECT COUNT(*) AS january_rows FROM demo_events PARTITION (p_jan);
SELECT COUNT(*) AS february_rows FROM demo_events PARTITION (p_feb);
EXPLAIN
SELECT id FROM demo_events WHERE d>='2026-02-01' AND d<'2026-03-01';
-- 一月 4 条、二月 2 条。检查计划的 partitions 列，二月查询只需访问二月分区。
-- 裁剪决定访问哪些分区。单个大分区内部仍可能需要索引。
-- 练习：比较仅按 id 过滤时的计划。日常运维还应监控未来分区是否准备好。
DROP TABLE demo_events;
