-- ============================================================
-- MySQL 8.4  |  22  InnoDB日志与长事务
-- 崩溃恢复、回滚、复制分别依靠哪些日志？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 查看当前设置，不修改整个实例的刷盘或复制策略。
SELECT @@innodb_flush_log_at_trx_commit AS redo_policy,@@sync_binlog AS binlog_policy,
       @@log_bin AS binlog_enabled,@@binlog_format AS binlog_format;
SHOW SESSION STATUS LIKE 'Com_rollback';

-- 修改一行，在提交前看到本事务的结果，再回滚。
START TRANSACTION;
UPDATE products SET stock=stock+10 WHERE id=11;
SELECT stock FROM products WHERE id=11; -- 15
ROLLBACK;
SELECT stock FROM products WHERE id=11; -- 5
SHOW SESSION STATUS LIKE 'Com_rollback';

-- undo 记录回滚所需信息，也让快照读能沿版本链找到旧值。
-- redo 让 InnoDB 在崩溃恢复时重放必要的修改，脏页无需在每条事务提交时全部落盘。
-- binlog 是服务器层变更日志，可供复制及结合全量备份的时间点恢复使用。
-- 这三类日志各自解决不同问题。Com_rollback 统计命令次数，无法据此计算 undo 字节数。

-- 排查长事务（需要相应权限）。长快照会让部分旧版本不能及时清理。
-- SELECT trx_mysql_thread_id,trx_started,trx_state,trx_rows_locked,trx_rows_modified
-- FROM information_schema.innodb_trx ORDER BY trx_started;
-- 观察最早开始的事务和应用请求是否匹配，尤其注意持有事务却不再发 SQL 的连接。
-- 练习：分别从“回滚当前扣减”和“找回昨日误删订单”两个需求选择工具。
