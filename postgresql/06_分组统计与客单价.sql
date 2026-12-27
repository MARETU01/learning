-- ============================================================
-- PostgreSQL 17  |  06  分组统计与客单价
-- 为什么对明细求平均值算不出客单价？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 每单先汇总一次，再按人汇总。WHERE 在分组前筛选，HAVING 在分组后筛选。
WITH totals AS (
    SELECT o.customer_id,o.id,SUM(i.qty*i.unit_price) AS amount
    FROM orders o JOIN order_items i ON i.order_id=o.id
    WHERE o.status='paid' GROUP BY o.customer_id,o.id
)
SELECT customer_id,COUNT(*) AS orders_paid, SUM(amount) AS sales,
       ROUND(AVG(amount),2) AS avg_order,MAX(amount) AS biggest
FROM totals GROUP BY customer_id HAVING SUM(amount)>=300 ORDER BY customer_id;
-- 两人各贡献 300，客单价均为 150，最大单却分别是 220 和 160。
-- 如果 AVG(qty*unit_price) 直接对已付款明细取平均，分母会变成 6，结果为 100。

-- 同一次扫描统计不同状态。分母是该顾客的全部订单，小赵有两单却没有付款。
SELECT customer_id,COUNT(*) AS placed,
       COUNT(*) FILTER (WHERE status='paid') AS paid,
       ROUND(100.0*SUM(CASE WHEN status='paid' THEN 1 ELSE 0 END)
             /NULLIF(COUNT(*),0),1) AS paid_pct
FROM orders GROUP BY customer_id ORDER BY customer_id;
-- 练习：加入 customers 保留小周。分母应改为 COUNT(o.id)，再决定无订单时显示 NULL 还是 0。
