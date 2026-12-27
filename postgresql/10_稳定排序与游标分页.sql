-- ============================================================
-- PostgreSQL 17  |  10  稳定排序与游标分页
-- 分页边界的两条创建时间相同，如何避免遗漏？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 先复现第一页。仅按时间排序，102 和 103 的顺序不确定。加入唯一键使排序稳定。
SELECT id,created_at FROM orders ORDER BY created_at,id LIMIT 2; -- 101、102

-- 页码分页可直接跳页，深分页需要先找到并跳过前面的行。
SELECT id,created_at FROM orders ORDER BY created_at,id LIMIT 2 OFFSET 2; -- 103、104

-- 游标分页，把上页最后一行的两个排序字段一起传回。这里只传时间会漏掉 103。
SELECT id,created_at FROM orders
WHERE created_at>'2026-01-02 10:00:00'
   OR (created_at='2026-01-02 10:00:00' AND id>102)
ORDER BY created_at,id LIMIT 2;
-- 面向所有顾客的查询可评估索引 (created_at,id)。单个顾客有现成的 ix_customer_time。
-- 降序翻页需同时反转两个比较符和排序方向。游标字段应尽量稳定且非空。

-- 练习：指定顾客 2，按从新到旧翻到第二页，每页一条。
SELECT id,created_at FROM orders WHERE customer_id=2
  AND (created_at,id)<('2026-02-01 00:00:00',105)
ORDER BY created_at DESC,id DESC LIMIT 1; -- 102
-- 并发插入或修改排序键可能改变后续页。导出固定时刻的数据还要考虑快照。
