-- ============================================================
-- MySQL 8.4  |  12  联合索引与覆盖索引
-- 哪些查询能利用同一份索引，哪些查询需要另做设计？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 先看索引字段顺序。ix_customer_time 按 customer_id、created_at、id 排列。
SHOW INDEX FROM orders;
EXPLAIN SELECT id,created_at FROM orders
WHERE customer_id=1 AND created_at>='2026-01-01' ORDER BY created_at,id;
-- 依次观察 possible_keys、key、key_len、rows、Extra。
-- Using index 表示所需数据可从索引得到。Using index condition 表示部分条件在存储引擎下推判断。
-- InnoDB 的二级索引叶子保存主键值。查询 status 时通常还要访问聚簇索引。
EXPLAIN SELECT id,status FROM orders
WHERE customer_id=1 AND created_at>='2026-01-01' ORDER BY created_at,id;

-- 去掉首列后，同一天的订单可能散在多段顾客区间里。比较访问方式，留意全索引扫描。
EXPLAIN SELECT id FROM orders WHERE created_at>='2026-02-01';
-- 观察函数包裹列与范围写法的差别。表仅六行，优化器也可能选择全表扫描。
EXPLAIN SELECT id FROM orders WHERE customer_id=1 AND YEAR(created_at)=2026;
EXPLAIN SELECT id FROM orders WHERE customer_id=1
AND created_at>='2026-01-01' AND created_at<'2027-01-01';
-- 实践：统计各类查询频率，再决定是否值得给时间单列建索引。每个额外索引都会增加写入成本。
