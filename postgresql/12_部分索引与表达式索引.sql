-- ============================================================
-- PostgreSQL 17  |  12  部分索引与表达式索引
-- 哪些查询能利用同一份索引，哪些查询需要另做设计？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 待支付订单很少时，只为该子集维护索引。INCLUDE 的列能被返回，但不参与键的排序。
BEGIN;
CREATE INDEX demo_pending ON orders(created_at,id) INCLUDE(customer_id) WHERE status='pending';
EXPLAIN (COSTS OFF) SELECT customer_id FROM orders
WHERE status='pending' ORDER BY created_at,id LIMIT 5;
-- 小表往往选顺序扫描。仅在当前事务内提高顺序扫描代价，验证索引是否可用。
SET LOCAL enable_seqscan=off;
EXPLAIN (COSTS OFF) SELECT customer_id FROM orders
WHERE status='pending' ORDER BY created_at,id LIMIT 5;
-- 改成 status IN ('pending','paid') 后，结果可能包含索引中没有的行，无法单独靠它满足查询。
EXPLAIN (COSTS OFF) SELECT customer_id FROM orders
WHERE status IN ('pending','paid') ORDER BY created_at,id LIMIT 5;

-- 普通 UNIQUE(email) 不等于按小写值唯一。建立表达式唯一索引前先排查历史重复。
SELECT lower(email),count(*) FROM customers GROUP BY lower(email) HAVING count(*)>1;
CREATE UNIQUE INDEX demo_email_lower ON customers(lower(email));
EXPLAIN (COSTS OFF) SELECT id FROM customers WHERE lower(email)='lin@example.org';
ROLLBACK;
-- 练习：把 WHERE 改成 email='lin@example.org'。留意普通唯一索引和表达式索引的选择。
