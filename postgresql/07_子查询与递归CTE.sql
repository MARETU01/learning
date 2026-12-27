-- ============================================================
-- PostgreSQL 17  |  07  子查询与递归CTE
-- 没有订单的日期怎样也显示为零？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 相关子查询引用外层当前商品，查找存在低于现价的历史成交记录的商品。
SELECT p.id,p.title FROM products p
WHERE EXISTS (SELECT 1 FROM order_items i JOIN orders o ON o.id=i.order_id
              WHERE i.product_id=p.id AND i.unit_price<p.price AND o.status='paid');
-- 预期只有键盘。EXISTS 表达“至少有一条”，不用再为重复匹配去重。

-- 递归 CTE 的起点是 1 月 1 日，每次推进一天。停止条件决定最后一天是否出现。
WITH RECURSIVE days(d) AS (
    SELECT DATE '2026-01-01'
    UNION ALL
    SELECT d+1 FROM days WHERE d<DATE '2026-01-04'
), sales AS (
    SELECT CAST(o.created_at AS DATE) AS d,SUM(qty*unit_price) AS amount
    FROM orders o JOIN order_items i ON i.order_id=o.id
    WHERE o.status='paid' GROUP BY CAST(o.created_at AS DATE)
)
SELECT days.d,COALESCE(sales.amount,0) AS revenue
FROM days LEFT JOIN sales ON sales.d=days.d ORDER BY days.d;
-- 220、240、0、0。第三天有取消单，第四天一笔订单都没有。
-- 另一种写法 SELECT d::date FROM generate_series(DATE '2026-01-01', DATE '2026-01-04', INTERVAL '1 day') d;
-- 练习：把区间改成一整月，再把每天金额相加，应等于 460。
