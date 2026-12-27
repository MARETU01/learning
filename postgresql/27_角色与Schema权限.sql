-- ============================================================
-- PostgreSQL 17  |  27  角色与Schema权限
-- 报表只需要读取四张表，应该授予哪些权限？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 角色可以拥有对象、被授予权限或允许登录。默认只查看当前身份的有效权限。
SELECT session_user,current_user,current_database();
SELECT has_database_privilege(current_database(),'CONNECT') AS can_connect,
       has_schema_privilege('learn_shop','USAGE') AS can_resolve,
       has_table_privilege('learn_shop.orders','SELECT') AS can_read;
-- USAGE 允许查找 schema 内对象，不会自动授予表的 SELECT。

-- 下面是独立实例中的管理实验，默认不创建角色。账号认证方式由管理员配置。
-- CREATE ROLE learn_reporter NOLOGIN;
-- CREATE ROLE learn_analyst LOGIN;
-- GRANT CONNECT ON DATABASE learn_pg TO learn_reporter;
-- GRANT USAGE ON SCHEMA learn_shop TO learn_reporter;
-- GRANT SELECT ON learn_shop.orders,learn_shop.order_items,learn_shop.products TO learn_reporter;
-- GRANT SELECT(id,name,city) ON learn_shop.customers TO learn_reporter;
-- GRANT learn_reporter TO learn_analyst;
-- 管理员可以在事务内 SET LOCAL ROLE learn_analyst; 测试列级权限后回滚。
-- SELECT name FROM learn_shop.customers; 应通过，SELECT email 应被拒绝，前提是没有其他授权。
-- 通过 PUBLIC、继承角色或对象所有权得到的权限也会生效，需要一并检查。
-- ALTER DEFAULT PRIVILEGES 只影响指定创建者日后创建的对象。序列的访问权限也要独立评估。
