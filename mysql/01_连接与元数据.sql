-- ============================================================
-- MySQL 8.4  |  01  连接与元数据
-- 我连到了哪个实例，表结构和约束在哪里查？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 在宿主机连接：mysql -h 127.0.0.1 -P 3306 -u student -p learn_mysql
-- mysql 客户端中，\s 查看连接，\G 代替分号以竖排显示，exit 退出。
SELECT VERSION(), DATABASE(), USER(), CURRENT_USER(), CONNECTION_ID();
-- USER() 是连接提供的用户与来源，CURRENT_USER() 是实际用于权限检查的账号。
SELECT @@session.sql_mode, @@session.time_zone, @@session.transaction_isolation,
       @@session.autocommit, @@character_set_connection;
SHOW TABLES;
SHOW CREATE TABLE order_items;
SHOW INDEX FROM orders;

-- 使用元数据找出所有引用 orders 的列。比在业务代码中猜关联可靠。
SELECT table_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema=DATABASE() AND referenced_table_name='orders';
-- 预期 order_items.order_id -> orders.id。思考直接删除订单 101 会触发什么约束？
-- SHOW TABLE STATUS 中 InnoDB 的行数通常是估计值。需要精确计数时使用 COUNT(*)。
