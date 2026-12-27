-- ============================================================
-- PostgreSQL 17  |  13  事务与保存点
-- 同一笔订单中第二件商品缺货，如何保留第一步再决定是否提交？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

BEGIN;
UPDATE products SET stock=stock-1 WHERE id=11 AND stock>=1;
SAVEPOINT keyboard_reserved;
UPDATE products SET stock=stock-2 WHERE id=12 AND stock>=2;
SELECT id,stock FROM products WHERE id IN (11,12) ORDER BY id; -- 4、6

-- 假设买家放弃鼠标，撤销保存点以来的变化。
ROLLBACK TO SAVEPOINT keyboard_reserved;
SELECT id,stock FROM products WHERE id IN (11,12) ORDER BY id; -- 4、8
RELEASE SAVEPOINT keyboard_reserved;

-- 台灯库存不足。这条语句能执行成功，但匹配行数为 0，程序必须识别业务失败。
UPDATE products SET stock=stock-1 WHERE id=15 AND stock>=1 RETURNING id,stock;
-- RETURNING 返回零行。若语句本身报错，事务会进入失败状态，先回滚事务或回到保存点。
ROLLBACK;
SELECT id,stock FROM products WHERE id IN (11,12,15) ORDER BY id; -- 5、8、0
-- 练习：如果要求所有商品都能发货才下单，任意一件失败时应该回到哪里？
