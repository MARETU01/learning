-- ============================================================
-- PostgreSQL 17  |  24  触发器与库存审计
-- 如何只记录真正发生的库存变化，回滚时审计行会留下吗？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 使用独立的库存和审计表，避免给基础数据留下触发器。
BEGIN;
CREATE TABLE demo_inventory (sku INT PRIMARY KEY, stock INT NOT NULL CHECK(stock>=0));
CREATE TABLE demo_audit (
    sku INT NOT NULL, old_stock INT NOT NULL, new_stock INT NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO demo_inventory VALUES (11,5);
CREATE FUNCTION demo_record_stock() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO learn_shop.demo_audit(sku,old_stock,new_stock) VALUES(NEW.sku,OLD.stock,NEW.stock);
    RETURN NEW;
END;
$$;
CREATE TRIGGER demo_stock_change AFTER UPDATE OF stock ON demo_inventory
FOR EACH ROW WHEN (OLD.stock IS DISTINCT FROM NEW.stock) EXECUTE FUNCTION demo_record_stock();
SAVEPOINT before_sale;
UPDATE demo_inventory SET stock=4 WHERE sku=11;
UPDATE demo_inventory SET stock=4 WHERE sku=11;
SELECT * FROM demo_audit; -- 只出现一行 5 -> 4
ROLLBACK TO SAVEPOINT before_sale;
SELECT COUNT(*) AS audit_rows FROM demo_audit; -- 0
-- 审计行与业务变更一起回滚。如果还要保留失败尝试，应另外设计独立的日志记录。
-- 批量更新会逐行触发，检查额外写入量、锁顺序和审计数据的保留周期。
ROLLBACK;
