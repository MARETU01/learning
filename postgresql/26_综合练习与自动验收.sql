-- ============================================================
-- PostgreSQL 17  |  26  综合练习与自动验收
-- 能否在保留零消费顾客的同时，得到正确的营收和商品销量？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 先尝试自己写，再与下面结果比对。只统计 paid，金额取成交价，销量按件数。
-- 题一：每位顾客消费多少，零消费顾客排在最后且按编号稳定排序。
SELECT c.id,c.name,COALESCE(SUM(i.qty*i.unit_price),0) AS spend
FROM customers c LEFT JOIN orders o ON o.customer_id=c.id AND o.status='paid'
LEFT JOIN order_items i ON i.order_id=o.id
GROUP BY c.id,c.name ORDER BY spend DESC,c.id;
-- 题二：已付款商品销量前三。并列时商品号小的在前。
SELECT i.product_id,SUM(i.qty) AS units FROM order_items i
JOIN orders o ON o.id=i.order_id WHERE o.status='paid'
GROUP BY i.product_id ORDER BY units DESC,i.product_id LIMIT 3;
-- 顾客消费 300、300、0、0。前三名为数据线 4 件、鼠标 3 件、键盘 1 件。
-- 支架也售出 1 件。练习：用 DENSE_RANK 让第三名并列的都进入结果。

-- 自动验收。任何检查得到 0 或 NULL，插入都会失败，客户端应退出并报告错误。
CREATE TEMPORARY TABLE demo_checks (
    test_name VARCHAR(40) PRIMARY KEY, passed INT NOT NULL CHECK(passed=1)
);
INSERT INTO demo_checks
SELECT 'customers',CASE WHEN COUNT(*)=4 THEN 1 ELSE 0 END FROM customers
UNION ALL SELECT 'products',CASE WHEN COUNT(*)=5 THEN 1 ELSE 0 END FROM products
UNION ALL SELECT 'orders',CASE WHEN COUNT(*)=6 THEN 1 ELSE 0 END FROM orders
UNION ALL SELECT 'items',CASE WHEN COUNT(*)=8 THEN 1 ELSE 0 END FROM order_items
UNION ALL SELECT 'stock',CASE WHEN SUM(stock)=45 AND MIN(CASE WHEN id=11 THEN stock END)=5
                              THEN 1 ELSE 0 END FROM products
UNION ALL SELECT 'paid',CASE WHEN COUNT(DISTINCT o.id)=4 AND SUM(i.qty*i.unit_price)=600
                             THEN 1 ELSE 0 END
FROM orders o JOIN order_items i ON i.order_id=o.id WHERE o.status='paid';
SELECT * FROM demo_checks ORDER BY test_name;
DROP TABLE demo_checks;
-- 这里验证关键业务基线，不能代替每一行的完整备份校验。
