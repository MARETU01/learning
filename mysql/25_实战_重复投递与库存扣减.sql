-- ============================================================
-- MySQL 8.4  |  25  实战_重复投递与库存扣减
-- 消息处理成功后，消费者在提交进度前崩溃，再次收到同一条消息怎么办？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 对照 kafka/12。把消息 ID 存到业务库，让“已处理”与库存修改处于同一事务。
-- 临时表模拟处理台账，方便复练。实际部署必须改成持久表，让所有消费者共享。
CREATE TEMPORARY TABLE demo_inbox (
    event_id VARCHAR(30) PRIMARY KEY, product_id INT NOT NULL,
    qty INT NOT NULL CHECK(qty>0), applied INT NOT NULL DEFAULT 0
);
START TRANSACTION;
INSERT INTO demo_inbox(event_id,product_id,qty) VALUES ('evt-7',11,2)
ON DUPLICATE KEY UPDATE applied=applied;
-- 条件要同时校验事件身份、内容、是否已处理以及库存是否充足。
UPDATE products p JOIN demo_inbox i ON i.product_id=p.id
SET p.stock=p.stock-i.qty,i.applied=1
WHERE i.event_id='evt-7' AND i.product_id=11 AND i.qty=2 AND i.applied=0 AND p.stock>=i.qty;
SELECT stock FROM products WHERE id=11; -- 3

-- 模拟同一事件重投。为允许最后回滚，本实验用同一事务模拟持久化后的状态。
INSERT INTO demo_inbox(event_id,product_id,qty) VALUES ('evt-7',11,2)
ON DUPLICATE KEY UPDATE applied=applied;
UPDATE products p JOIN demo_inbox i ON i.product_id=p.id
SET p.stock=p.stock-i.qty,i.applied=1
WHERE i.event_id='evt-7' AND i.product_id=11 AND i.qty=2 AND i.applied=0 AND p.stock>=i.qty;
SELECT i.*,p.stock FROM demo_inbox i JOIN products p ON p.id=i.product_id; -- applied=1，仍为 3
ROLLBACK;
DROP TEMPORARY TABLE demo_inbox;

-- 生产流程：核对台账内容相同且 applied=1 才提交事务，随后确认 Kafka 消费进度。
-- 同一个 ID 对应不同内容要报警。库存不足或商品不存在时不能按重复成功处理。
-- 练习：把两次请求中的数量和对应校验条件都改成 6，观察库存保持 5、applied 保持 0。
