-- ============================================================
-- PostgreSQL 17  |  01  连接与元数据
-- 我连到了哪个实例，表结构和约束在哪里查？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 连接示例：psql -h 127.0.0.1 -p 5432 -U student -d learn_pg
-- \conninfo、\dn、\dt learn_shop.*、\d+ learn_shop.orders、\q 属于 psql 客户端命令。
SELECT version(), current_database(), current_user, current_schema(), pg_backend_pid();
SHOW search_path;
SHOW transaction_isolation;
SHOW timezone;

-- 实例可以有多个数据库，连接进入一个数据库，数据库里又可以有多个 schema。
-- search_path 决定未限定名字的查找顺序。正式服务只应信任受控的 schema。
SELECT table_schema, table_name FROM information_schema.tables
WHERE table_schema='learn_shop' ORDER BY table_name;

-- regclass 将对象名解析成内部标识，pg_get_constraintdef 还原可读的约束。
SELECT conname, contype, pg_get_constraintdef(oid) AS definition
FROM pg_constraint WHERE conrelid='learn_shop.order_items'::regclass
ORDER BY contype, conname;
-- p 表示主键，f 表示外键，c 表示检查约束。找出两条外键各自引用的列。
SELECT indexname,indexdef FROM pg_indexes
WHERE schemaname='learn_shop' AND tablename='orders';
