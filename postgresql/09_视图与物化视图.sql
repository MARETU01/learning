-- ============================================================
-- PostgreSQL 17  |  09  视图与物化视图
-- 如何让订单详情和报表共用同一套金额口径？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

BEGIN;
CREATE VIEW demo_paid_totals AS
SELECT o.id,o.customer_id,SUM(i.qty*i.unit_price) AS amount
FROM orders o JOIN order_items i ON o.id=i.order_id
WHERE o.status='paid' GROUP BY o.id,o.customer_id;
SELECT * FROM demo_paid_totals ORDER BY id;
SELECT customer_id,SUM(amount) AS sales FROM demo_paid_totals
GROUP BY customer_id ORDER BY customer_id;
-- 视图保存查询定义。聚合结果无法唯一映射到一行明细，不适合直接更新。

CREATE MATERIALIZED VIEW demo_report AS SELECT * FROM demo_paid_totals;
UPDATE orders SET status='cancelled' WHERE id=101;
SELECT (SELECT SUM(amount) FROM demo_paid_totals) AS live_sales,
       (SELECT SUM(amount) FROM demo_report) AS cached_sales; -- 380 与 600
REFRESH MATERIALIZED VIEW demo_report;
SELECT SUM(amount) FROM demo_report;  -- 380
-- 普通刷新可能阻塞读取。并发刷新要求已填充且有覆盖所有行的合适唯一索引。
ROLLBACK; -- 撤销订单修改和两份视图
