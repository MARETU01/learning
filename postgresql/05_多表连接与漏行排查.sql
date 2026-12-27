-- ============================================================
-- PostgreSQL 17  |  05  多表连接与漏行排查
-- 怎样保留所有顾客，同时避免把两件商品算成两笔订单？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- LEFT JOIN 先决定哪些订单可以匹配，再保留没有匹配记录的顾客。
SELECT c.id,c.name,COUNT(o.id) AS paid_orders,COUNT(*) AS joined_rows
FROM customers c LEFT JOIN orders o ON o.customer_id=c.id AND o.status='paid'
GROUP BY c.id,c.name ORDER BY c.id;
-- 预期 paid_orders 依次为 2、2、0、0。最后两行的 COUNT(*) 为 1，含补出的空行。
-- 练习：把状态条件移到 WHERE，解释为什么后两位顾客消失。

-- 第二次连接将结果的粒度从订单变成订单明细。101 和 105 各贡献两行。
SELECT COUNT(*) AS line_count, COUNT(DISTINCT o.id) AS order_count,
       SUM(i.qty*i.unit_price) AS revenue, SUM(i.qty*p.price) AS at_current_price
FROM orders o JOIN order_items i ON i.order_id=o.id
JOIN products p ON p.id=i.product_id WHERE o.status='paid';
-- 6 行、4 单、实付 600。按现在的标价重算得到 620，差额来自 101 号订单的键盘。

-- NOT EXISTS 在找到匹配项时即可排除该顾客。小赵没付过款，小周从未下单。
SELECT c.name FROM customers c WHERE NOT EXISTS
    (SELECT 1 FROM orders o WHERE o.customer_id=c.id AND o.status='paid')
ORDER BY c.id;
-- 去掉状态条件后只剩谁？如果用 NOT IN，注意子查询结果含 NULL 时的三值逻辑。
