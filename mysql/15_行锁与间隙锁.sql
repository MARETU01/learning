-- ============================================================
-- MySQL 8.4  |  15  行锁与间隙锁
-- 一名顾客锁住键盘库存，其他连接还能读、改或者跳过这条记录吗？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 单连接先体验锁定单行，事务结束时释放。
START TRANSACTION;
SELECT id,stock FROM products WHERE id=11 FOR UPDATE;
ROLLBACK;

-- 双会话实验，在 A 中执行后暂时保持事务。
-- A> START TRANSACTION;
-- A> SELECT id FROM products WHERE id=11 FOR UPDATE;
-- B> START TRANSACTION;
-- B> SELECT stock FROM products WHERE id=11; -- 普通快照读通常仍能返回 5
-- B> SELECT id FROM products WHERE id IN (11,12) ORDER BY id FOR UPDATE SKIP LOCKED;
-- 只看到 12。接着立即尝试取得冲突的锁，不无限等待。
-- B> SELECT id FROM products WHERE id=11 FOR UPDATE NOWAIT;
-- 预期报锁不可用。先回滚 B，再回滚 A。
-- B> ROLLBACK;
-- A> ROLLBACK;

-- 范围锁选做。在 InnoDB 的 REPEATABLE READ 下，范围扫描可能锁住索引记录之间的间隙。
-- A> SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
-- A> START TRANSACTION;
-- A> SELECT id FROM orders WHERE id>=105 AND id<110 FOR UPDATE;
-- B> SET SESSION innodb_lock_wait_timeout=3;
-- B> START TRANSACTION;
-- B> INSERT INTO orders VALUES(108,1,'pending','2026-03-01 00:00:00');
-- 插入可能因范围末端间隙被锁而超时。对比 A 只用唯一主键等值查找 105 的结果。
-- 无论是否超时，两边都执行 ROLLBACK。关闭 B 连接恢复会话设置。
