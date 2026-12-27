-- ============================================================
-- MySQL 8.4  |  19  存储过程与输入校验
-- 怎样把订单金额计算封装成可复用的查询，并处理不存在的订单？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- DELIMITER 是 mysql 客户端指令，避免过程内部的分号提前结束 CREATE。
-- CREATE/DROP PROCEDURE 会改变数据库对象，请在练习库内用独立连接运行。
DELIMITER //
CREATE PROCEDURE demo_order_total(IN p_order INT, OUT p_amount DECIMAL(12,2))
READS SQL DATA
BEGIN
    IF NOT EXISTS (SELECT 1 FROM orders WHERE id=p_order) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Unknown order';
    END IF;
    SELECT COALESCE(SUM(qty*unit_price),0) INTO p_amount
    FROM order_items WHERE order_id=p_order;
END//
DELIMITER ;

CALL demo_order_total(101,@amount);
SELECT @amount AS first_order; -- 220
CALL demo_order_total(105,@amount);
SELECT @amount AS second_order; -- 140
-- 选做：单独创建过程后调用 CALL demo_order_total(999,@amount); 应抛出自定义异常。
-- @amount 只属于当前连接，连接池复用时不要依赖上一次留下的值。
DROP PROCEDURE demo_order_total;
-- 批量计算很多订单时优先使用第 06 课的集合查询，避免逐行调用过程。
