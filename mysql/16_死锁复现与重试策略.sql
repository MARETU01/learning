-- ============================================================
-- MySQL 8.4  |  16  死锁复现与重试策略
-- 为什么两个事务各自只改两行，仍可能有一个被回滚？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 使用不同连接，严格按下面编号操作。默认只展示两行库存，复现步骤不自动执行。
SELECT id,stock FROM products WHERE id IN (11,12) ORDER BY id;
-- 1. A> START TRANSACTION;
-- 2. B> START TRANSACTION;
-- 3. A> UPDATE products SET stock=stock+1 WHERE id=11;
-- 4. B> UPDATE products SET stock=stock+1 WHERE id=12;
-- 5. A> UPDATE products SET stock=stock+1 WHERE id=12;
--    保持 A 等待，转到 B 操作。
-- 6. B> UPDATE products SET stock=stock+1 WHERE id=11;
-- 两边形成循环等待，通常一边收到 错误 1213（SQLSTATE 40001）。不能假定最后发起请求的一定被选中。
-- 7. 在两个终端分别 ROLLBACK，再核对库存仍为 5、8。

-- 诊断：有权限时用 SHOW ENGINE INNODB STATUS 查看最近一次死锁。
-- 避免：让所有请求按商品 ID 升序加锁，事务外完成耗时的网络请求。
-- 恢复：仅对已识别的瞬时错误有限重试，重新获取快照并重做整笔业务。
-- 锁等待超时 1205 默认可能只回滚当前语句，应用应明确回滚整个业务事务。
-- 练习：让 B 也先锁 11。它会排队，A 获取 12 时就不会再形成上述环路。
