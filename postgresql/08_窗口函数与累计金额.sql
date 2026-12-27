-- ============================================================
-- PostgreSQL 17  |  08  窗口函数与累计金额
-- 同一时刻的两笔付款，累计值要一起跳变还是逐笔变化？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- GROUP BY 将同一订单压成一行，窗口函数保留这四行，在行上附加排名与累计值。
WITH paid AS (
    SELECT o.id,o.customer_id,o.created_at,SUM(qty*unit_price) AS amount
    FROM orders o JOIN order_items i ON i.order_id=o.id
    WHERE status='paid' GROUP BY o.id,o.customer_id,o.created_at
)
SELECT id,amount,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY created_at,id) AS purchase_no,
       LAG(amount) OVER (PARTITION BY customer_id ORDER BY created_at,id) AS previous_amount,
       SUM(amount) OVER (ORDER BY created_at) AS by_time,
       SUM(amount) OVER (ORDER BY created_at,id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS by_row
FROM paid ORDER BY created_at,id;
-- 102 和 103 时间相同。默认窗口包含相同排序值的同伴，两行 by_time 都是 460。
-- by_row 明确逐行累计并用 id 打破平局，依次得到 220、380、460、600。

-- 每人最新一单。窗口结果在外层过滤，避免在同一层 WHERE 引用 rn。
WITH ranked AS (
    SELECT id,customer_id,status,ROW_NUMBER() OVER
        (PARTITION BY customer_id ORDER BY created_at DESC,id DESC) AS rn
    FROM orders
)
SELECT * FROM ranked WHERE rn=1 ORDER BY customer_id;
-- 预期 103、105、106。练习：改为最近一笔已支付订单，状态条件应该放在哪一层？
