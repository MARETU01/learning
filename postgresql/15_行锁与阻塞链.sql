-- ============================================================
-- PostgreSQL 17  |  15  行锁与阻塞链
-- 一名顾客锁住键盘库存，其他连接还能读、改或者跳过这条记录吗？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 单连接先体验锁定单行，事务结束时释放。
BEGIN;
SELECT id,stock FROM products WHERE id=11 FOR UPDATE;
ROLLBACK;

-- 双会话实验，在 A 中执行后暂时保持事务。
-- A> BEGIN;
-- A> SELECT id FROM products WHERE id=11 FOR UPDATE;
-- B> BEGIN;
-- B> SELECT stock FROM products WHERE id=11; -- 普通快照读通常仍能返回 5
-- B> SELECT id FROM products WHERE id IN (11,12) ORDER BY id FOR UPDATE SKIP LOCKED;
-- 只看到 12。接着立即尝试取得冲突的锁，不无限等待。
-- B> SELECT id FROM products WHERE id=11 FOR UPDATE NOWAIT;
-- 预期报锁不可用。先回滚 B，再回滚 A。
-- B> ROLLBACK;
-- A> ROLLBACK;

-- 第三个会话查看阻塞关系。要观察等待，先让 B 去掉 NOWAIT，并在 B 事务内设置
-- SET LOCAL lock_timeout='15s'; 超时后用 ROLLBACK 退出失败事务。
SELECT pid,state,wait_event_type,wait_event,pg_blocking_pids(pid) AS blockers
FROM pg_stat_activity WHERE datname=current_database() AND cardinality(pg_blocking_pids(pid))>0;
-- FOR NO KEY UPDATE 对不变更关键列的更新使用较弱的锁，与 FOR KEY SHARE 可以共存。
-- 表级锁名中的 ROW 并不能说明锁住了哪一行。排查时先找出阻塞的连接。
