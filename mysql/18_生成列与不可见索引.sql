-- ============================================================
-- MySQL 8.4  |  18  生成列与不可见索引
-- 高频 JSON 字段如何建立索引，又怎样模拟移除索引？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 将 JSON 里经常检索的字段投影为有类型、有长度上限的列。
CREATE TEMPORARY TABLE demo_catalog (
    id INT PRIMARY KEY, doc JSON NOT NULL,
    color VARCHAR(20) GENERATED ALWAYS AS
        (JSON_UNQUOTE(JSON_EXTRACT(doc,'$.color'))) STORED,
    INDEX ix_color(color)
);
INSERT INTO demo_catalog(id,doc) SELECT id,attrs FROM products;
SELECT id,color FROM demo_catalog WHERE color='black' ORDER BY id; -- 11、13
EXPLAIN SELECT id FROM demo_catalog WHERE color='black';

-- STORED 把表达式结果保存在行里，修改 doc 后自动更新。VIRTUAL 在读取时计算列值。
UPDATE demo_catalog SET doc=JSON_SET(doc,'$.color','white') WHERE id=13;
SELECT id,color FROM demo_catalog WHERE color='black'; -- 11

-- 让优化器默认不考虑这个索引。它仍占空间、承担写入维护成本。
ALTER TABLE demo_catalog ALTER INDEX ix_color INVISIBLE;
SHOW INDEX FROM demo_catalog;
EXPLAIN SELECT id FROM demo_catalog WHERE color='black';
ALTER TABLE demo_catalog ALTER INDEX ix_color VISIBLE;
DROP TEMPORARY TABLE demo_catalog;
-- 观察 possible_keys 与 Visible。字段类型固定、必须存在且经常参与关联时也可直接规范化为普通列。
