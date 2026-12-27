-- ============================================================
-- PostgreSQL 17  |  03  增删改查与冲突处理
-- 重复上报同一商品时，覆盖库存和累加库存有什么区别？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 临时表隔离写入。两个上游快照记录同一件商品，第二次传来的是最新总量。
CREATE TEMPORARY TABLE demo_stock (
    sku VARCHAR(10) PRIMARY KEY, stock INTEGER NOT NULL CHECK (stock >= 0)
);
INSERT INTO demo_stock VALUES ('K',5),('M',8);
BEGIN;
INSERT INTO demo_stock(sku,stock) VALUES ('K',7),('C',30)
ON CONFLICT (sku) DO UPDATE SET stock=EXCLUDED.stock
RETURNING sku,stock;
-- K 由 5 变为 7，C 新增。EXCLUDED 代表待插入的行。只想忽略重复时用 DO NOTHING。

-- 条件更新把检查和扣减合在一条语句里。没有匹配行代表未成功扣减。
UPDATE demo_stock SET stock=stock-2 WHERE sku='K' AND stock>=2 RETURNING *;

DELETE FROM demo_stock WHERE sku='M' RETURNING *;
SELECT * FROM demo_stock ORDER BY sku;  -- C=30, K=5
ROLLBACK;
SELECT * FROM demo_stock ORDER BY sku;  -- K=5, M=8
DROP TABLE demo_stock;
-- 若上游发来的是“新增 7 件”，需要累加并对事件去重，见第 25 课。
