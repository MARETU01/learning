-- ============================================================
-- PostgreSQL 17  |  18  数组范围与重叠判断
-- 数组可以怎样检索，两个相邻的时间段会冲突吗？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 用数组表达短小的标签集合。若每个标签还要关联负责人、权限，通常更适合单独建表。
BEGIN;
CREATE TEMP TABLE demo_slots (
    id INT PRIMARY KEY, tags TEXT[] NOT NULL, slot TSRANGE NOT NULL,
    CHECK (NOT isempty(slot))
);
INSERT INTO demo_slots VALUES
    (1,ARRAY['office','usb'],'[2026-01-02 09:00,2026-01-02 10:00)'),
    (2,ARRAY['office'],'[2026-01-02 10:00,2026-01-02 11:00)');
SELECT id,tags[1],cardinality(tags) FROM demo_slots WHERE tags @> ARRAY['usb'];
SELECT id,unnest(tags) AS tag FROM demo_slots ORDER BY id,tag;
-- 数组通常从下标 1 开始。@> 判断包含，&& 可以判断集合或范围有无交集。
SELECT id FROM demo_slots WHERE tags && ARRAY['usb','home'];
SELECT id,lower(slot),upper(slot) FROM demo_slots
WHERE slot @> TIMESTAMP '2026-01-02 10:00'; -- 只有 2，区间左闭右开
SELECT id FROM demo_slots WHERE slot && '[2026-01-02 09:30,2026-01-02 10:30)'::tsrange;

-- 一个资源的预约不能重叠。数据库用 GiST 排斥约束校验并发插入。
ALTER TABLE demo_slots ADD CONSTRAINT no_overlap EXCLUDE USING gist (slot WITH &&);
-- 选做：尝试插入 09:30 至 10:30 的第 3 行，观察约束报错，再回滚事务。
ROLLBACK;
