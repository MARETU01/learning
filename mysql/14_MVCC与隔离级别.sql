-- ============================================================
-- MySQL 8.4  |  14  MVCC与隔离级别
-- 另一个连接提交后，当前事务能看到新库存吗？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 独立运行时先识别当前会话。以下双会话步骤逐条复制，A 和 B 要连接同一练习库。
SELECT CONNECTION_ID(),@@transaction_isolation;
SELECT stock FROM products WHERE id=11; -- 初始 5，先确认没有其他练习在运行。

-- ① A 开事务并读取一次。普通 SELECT 取得读取快照。
-- SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- START TRANSACTION;
-- SELECT stock FROM products WHERE id=11;  -- 5
-- ② B 提交一次真实更新，仅在专用练习环境操作。
-- START TRANSACTION;
-- UPDATE products SET stock=stock-1 WHERE id=11 AND stock=5;
-- COMMIT;
-- ③ A 第二次普通读取仍为 5。结束事务后重新查询，看到 4。
-- SELECT stock FROM products WHERE id=11;
-- 进阶：同一事务执行 SELECT stock FROM products WHERE id=11 FOR UPDATE;
-- 锁定读可看到最新可用版本 4。不要混淆锁定读与普通一致性读。
-- ROLLBACK;
-- SELECT stock FROM products WHERE id=11;
-- ④ B 恢复基线，确认只修改一行。
-- START TRANSACTION;
-- UPDATE products SET stock=5 WHERE id=11 AND stock=4;
-- COMMIT;

-- 再把 A 的隔离级别改为 READ COMMITTED，重复全部步骤。第二次普通读取应为 4。
-- InnoDB 默认 REPEATABLE READ，普通快照读通常在第一次一致性读建立快照，旧版本可通过 undo 重建。
-- 多版本并发控制让读写在很多情况下可以并行，但不能消除两个写入者之间的锁冲突。
