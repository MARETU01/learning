-- ============================================================
-- PostgreSQL 17  |  22  MVCC清理与VACUUM
-- 更新过的旧行什么时候可以回收，为什么要维护统计信息？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- VACUUM 要在事务块之外执行。本例只维护临时表。临时表不由 autovacuum 维护。
CREATE TEMP TABLE demo_versions AS SELECT n AS id,0 AS revision FROM generate_series(1,5000) n;
ANALYZE demo_versions;
SELECT ctid,xmin,revision FROM demo_versions WHERE id=42;
UPDATE demo_versions SET revision=revision+1 WHERE id<=3000;
SELECT ctid,xmin,revision FROM demo_versions WHERE id=42;
-- 比较 ctid（物理位置）和 xmin（创建该行版本的事务标识）。二者都不适合当长期业务主键。

DELETE FROM demo_versions WHERE id>4000;
SELECT count(*) AS live, pg_relation_size('demo_versions') AS bytes FROM demo_versions;
VACUUM (ANALYZE) demo_versions;
SELECT reltuples,relpages FROM pg_class WHERE oid='demo_versions'::regclass;
SELECT count(*) AS live, pg_relation_size('demo_versions') AS bytes FROM demo_versions;
-- 两次 live 都是 4000。常规 VACUUM 主要回收空间供表内复用，文件不一定变小。
-- ANALYZE 更新统计估计。VACUUM FULL 会重写表并取得强锁，需额外空间与维护窗口。
DROP TABLE demo_versions;

-- 业务表监控。n_dead_tup 是估计值，统计更新也可能滞后。
SELECT relname,n_live_tup,n_dead_tup,last_autovacuum,last_autoanalyze
FROM pg_stat_user_tables WHERE schemaname='learn_shop' ORDER BY relname;
-- 长事务和旧快照可能推迟清理，检查 pg_stat_activity.xact_start 和 backend_xmin。
