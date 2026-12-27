-- ============================================================
-- PostgreSQL 17  |  17  JSONB查询与数组展开
-- 如何区分缺少颜色字段和显式写入 JSON null？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- JSONB 可用包含操作符和 GIN 索引，适合按属性筛选。-> 取 JSONB，->> 取文本。
SELECT id,attrs->>'color' AS color_text, attrs ? 'color' AS has_color,
       jsonb_typeof(attrs->'color') AS kind FROM products ORDER BY id;
-- 14 缺少键，15 的值是 JSON null。取文本都得到 SQL NULL，? 能区分两者。
SELECT id,title FROM products WHERE attrs @> '{"tags":["usb"]}' ORDER BY id;

-- LATERAL 允许右侧函数逐行使用左侧产品的属性。
SELECT t.tag,COUNT(*) AS uses_count FROM products p
CROSS JOIN LATERAL jsonb_array_elements_text(p.attrs->'tags') AS t(tag)
GROUP BY t.tag ORDER BY t.tag; -- home 1、office 2、usb 2

BEGIN;
UPDATE products SET attrs=jsonb_set(attrs,'{color}','"gray"') WHERE id=14 RETURNING attrs;
CREATE INDEX demo_attrs_gin ON products USING gin(attrs);
EXPLAIN SELECT id FROM products WHERE attrs @> '{"tags":["usb"]}';
ROLLBACK;
-- 默认 jsonb_ops 支持键存在与包含查询。jsonb_path_ops 可用于包含等查询，不能替代 ? 运算。
-- 小表可能顺序扫描。练习：用 LEFT JOIN LATERAL ... ON TRUE 保留没有标签的支架。
