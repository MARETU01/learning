-- ============================================================
-- PostgreSQL 17  |  21  并发领取任务与跳过锁
-- 两个后台消费者怎样领取不同的订单，又如何处理领取后崩溃？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 用 pending 订单模拟待办任务。让两个会话同时运行此事务，在最后回滚前暂停第一个会话。
-- 第一个会话锁住 106，第二个会话跳过已锁记录，返回空集合。
BEGIN;
WITH picked AS (
    SELECT id FROM orders WHERE status='pending'
    ORDER BY created_at,id LIMIT 1 FOR UPDATE SKIP LOCKED
)
SELECT orders.* FROM orders JOIN picked USING (id);
-- 真正领取时可将最后的 SELECT 改成 UPDATE ... FROM picked ... RETURNING。
ROLLBACK;
-- 只有这条查询返回空不能证明队列已清空。另一个事务可能尚未提交。
-- 生产设计建议使用独立任务表，按 (state,available_at,id) 建索引，避免锁住过多候选行。
-- 1. 在短事务中标记 running，记录 worker_id、租约截止时间和领取版本号，随后提交。
-- 2. 在事务外进行耗时处理。完成时按任务 ID 和领取版本号更新，防止过期 worker 覆盖新结果。
-- 3. 超时任务重新入队，超过尝试次数转入失败表。下游调用使用稳定的幂等键。
-- 练习：把 SKIP LOCKED 换成 NOWAIT，比较“没有可领任务”和“立即报锁冲突”的语义。
