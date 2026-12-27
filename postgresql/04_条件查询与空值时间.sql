-- ============================================================
-- PostgreSQL 17  |  04  条件查询与空值时间
-- 怎样让查询包含一月的最后一秒，又排除二月第一笔？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 半开区间可覆盖一整月，包括带小数秒的时间。索引列保持原样。
SELECT id, created_at, status FROM orders
WHERE created_at >= '2026-01-01' AND created_at < '2026-02-01'
ORDER BY created_at,id;  -- 101 ~ 104，105 正好在右边界
-- BETWEEN 的两端都包含。写成 BETWEEN '2026-01-01' AND '2026-01-31' 会漏掉 31 日白天。

-- NULL 的比较结果可能未知，WHERE 只保留 TRUE。
SELECT name, COALESCE(city,'未填') AS displayed_city
FROM customers WHERE city IS NULL OR city <> '上海' ORDER BY id;
-- 成都的阿川和未填的小周。下面写法也能做包含空值的差异比较。
SELECT name FROM customers WHERE city IS DISTINCT FROM '上海' ORDER BY id;

-- 字符长度和字节长度不同。utf8 编码的“数据线”有 3 个字符、9 个字节。
SELECT title,CHAR_LENGTH(title) AS chars,OCTET_LENGTH(title) AS bytes
FROM products WHERE title LIKE '数据%';
-- 练习：按创建月份分组，比较全部订单和已支付订单的数量。
SELECT date_trunc('month',created_at)::date AS month_start,
       COUNT(*) AS total, COUNT(*) FILTER (WHERE status='paid') AS paid
FROM orders GROUP BY 1 ORDER BY 1; -- 一月 4/3，二月 2/1
