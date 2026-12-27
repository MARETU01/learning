-- ============================================================
-- PostgreSQL 17  |  14  MVCC与隔离级别
-- 另一个连接提交后，当前事务能看到新库存吗？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 独立运行时先识别当前会话。以下双会话步骤逐条复制，A 和 B 要连接同一练习库。
SELECT pg_backend_pid(),current_setting('transaction_isolation');
SELECT stock FROM products WHERE id=11; -- 初始 5，先确认没有其他练习在运行。

-- ① A 开事务并读取一次。普通 SELECT 取得读取快照。
-- BEGIN ISOLATION LEVEL REPEATABLE READ;
-- SELECT stock FROM products WHERE id=11;  -- 5
-- ② B 提交一次真实更新，仅在专用练习环境操作。
-- BEGIN;
-- UPDATE products SET stock=stock-1 WHERE id=11 AND stock=5;
-- COMMIT;
-- ③ A 第二次普通读取仍为 5。结束事务后重新查询，看到 4。
-- SELECT stock FROM products WHERE id=11;
-- 进阶：若在此尝试 UPDATE 同一行，会遇到并发更新的序列化失败，须回滚并重试整个事务。
-- ROLLBACK;
-- SELECT stock FROM products WHERE id=11;
-- ④ B 恢复基线，确认只修改一行。
-- BEGIN;
-- UPDATE products SET stock=5 WHERE id=11 AND stock=4;
-- COMMIT;

-- 再把 A 的隔离级别改为 READ COMMITTED，重复全部步骤。第二次普通读取应为 4。
-- PostgreSQL 默认 READ COMMITTED，普通读取按语句取快照。老快照会延迟旧版本回收。
-- 多版本并发控制让读写在很多情况下可以并行，但不能消除两个写入者之间的锁冲突。
