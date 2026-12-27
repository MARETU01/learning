-- ============================================================
-- MySQL 8.4  |  17  JSON查询与数组展开
-- 如何区分缺少颜色字段和显式写入 JSON null？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- -> 保留 JSON 类型，->> 适合取文本。第 14 号商品缺少 color，第 15 号显式存为 null。
SELECT id,attrs->>'$.color' AS color_text,
       JSON_CONTAINS_PATH(attrs,'one','$.color') AS has_color,
       JSON_TYPE(attrs->'$.color') AS kind
FROM products ORDER BY id;
-- 对比最后两行 has_color 的 0 与 1。直接显示的 NULL 容易混淆，先看路径是否存在。

-- 找带 usb 标签的商品。JSON 字符串需要保留 JSON 引号。
SELECT id,title FROM products WHERE JSON_CONTAINS(attrs,'"usb"','$.tags') ORDER BY id;
-- 展开成一行一个标签，聚合出使用次数。空数组不会产生明细。
SELECT t.tag,COUNT(*) AS uses_count FROM products p
JOIN JSON_TABLE(p.attrs,'$.tags[*]' COLUMNS(tag VARCHAR(30) PATH '$')) AS t ON TRUE
GROUP BY t.tag ORDER BY t.tag; -- home 1、office 2、usb 2

START TRANSACTION;
UPDATE products SET attrs=JSON_SET(attrs,'$.color','gray') WHERE id=14;
SELECT attrs FROM products WHERE id=14;
ROLLBACK;
-- 练习：用 LEFT JOIN 保留没有标签的支架，用 COUNT(t.tag) 统计标签数。
