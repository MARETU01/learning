-- ============================================================
-- MySQL 8.4  |  09  视图与查询复用
-- 如何让订单详情和报表共用同一套金额口径？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- MySQL 的普通视图没有临时版本，故用专用名称。DDL 前请确保当前没有未提交的业务事务。
CREATE VIEW demo_paid_totals AS
SELECT o.id,o.customer_id,SUM(i.qty*i.unit_price) AS amount
FROM orders o JOIN order_items i ON o.id=i.order_id
WHERE o.status='paid' GROUP BY o.id,o.customer_id;
SELECT * FROM demo_paid_totals ORDER BY id;
SELECT customer_id,SUM(amount) AS sales FROM demo_paid_totals
GROUP BY customer_id ORDER BY customer_id;
-- 视图保存查询定义。聚合结果无法唯一映射到一行明细，不适合直接更新。

-- 临时快照只保存创建时的结果，普通视图每次反映查询可见的数据。
CREATE TEMPORARY TABLE demo_report AS SELECT * FROM demo_paid_totals;
START TRANSACTION;
UPDATE orders SET status='cancelled' WHERE id=101;
SELECT (SELECT SUM(amount) FROM demo_paid_totals) AS live_sales,
       (SELECT SUM(amount) FROM demo_report) AS cached_sales; -- 380 与 600
ROLLBACK;
DROP TEMPORARY TABLE demo_report;
DROP VIEW demo_paid_totals;
-- 真实报表缓存需要自行安排刷新、失败恢复和过期时间。
