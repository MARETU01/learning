-- ============================================================
-- PostgreSQL 17  |  16  死锁复现与重试策略
-- 为什么两个事务各自只改两行，仍可能有一个被回滚？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 使用不同连接，严格按下面编号操作。默认只展示两行库存，复现步骤不自动执行。
SELECT id,stock FROM products WHERE id IN (11,12) ORDER BY id;
-- 1. A> BEGIN;
-- 2. B> BEGIN;
-- 3. A> UPDATE products SET stock=stock+1 WHERE id=11;
-- 4. B> UPDATE products SET stock=stock+1 WHERE id=12;
-- 5. A> UPDATE products SET stock=stock+1 WHERE id=12;
--    保持 A 等待，转到 B 操作。
-- 6. B> UPDATE products SET stock=stock+1 WHERE id=11;
-- 两边形成循环等待，通常一边收到 SQLSTATE 40P01。不能假定最后发起请求的一定被选中。
-- 7. 在两个终端分别 ROLLBACK，再核对库存仍为 5、8。

-- 诊断：检查数据库日志中的 deadlock detected 与相互等待的进程信息。
-- 避免：让所有请求按商品 ID 升序加锁，事务外完成耗时的网络请求。
-- 恢复：仅对已识别的瞬时错误有限重试，重新获取快照并重做整笔业务。
-- SERIALIZABLE 下还要处理 40001。遇到失败先结束旧事务。
-- 练习：让 B 也先锁 11。它会排队，A 获取 12 时就不会再形成上述环路。
