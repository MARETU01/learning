-- ============================================================
-- MySQL 8.4  |  27  账号角色与权限边界
-- 报表只需要读取四张表，应该授予哪些权限？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 默认只观察连接的权限。实际建账号、授予权限的示例均为注释。
SELECT USER() AS login_identity,CURRENT_USER() AS matched_account,CURRENT_ROLE() AS active_roles;
SHOW GRANTS;
-- MySQL 用用户名和来源主机共同识别账号，同名不同 Host 可以有不同权限。
-- 用下列查询列出直接授予的表级权限。库级授权不一定逐表出现在这里。
SELECT grantee,table_name,privilege_type FROM information_schema.table_privileges
WHERE table_schema=DATABASE() ORDER BY grantee,table_name,privilege_type;

-- 以下仅供独立实例的管理员逐步实验。账号使用随机密码，生成结果应妥善保管。
-- CREATE ROLE 'learn_reporter';
-- GRANT SELECT ON learn_mysql.orders TO 'learn_reporter';
-- GRANT SELECT ON learn_mysql.order_items TO 'learn_reporter';
-- GRANT SELECT ON learn_mysql.products TO 'learn_reporter';
-- GRANT SELECT (id,name,city) ON learn_mysql.customers TO 'learn_reporter';
-- CREATE USER 'learn_analyst'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
-- GRANT 'learn_reporter' TO 'learn_analyst'@'localhost';
-- SET DEFAULT ROLE 'learn_reporter' TO 'learn_analyst'@'localhost';
-- 新连接测试：SELECT name FROM learn_mysql.customers; 应通过，读取 email 和写入库存应失败。
-- 即使只读角色也应限制接触的字段。不要把建表、管理账号或复制权限给报表程序。
