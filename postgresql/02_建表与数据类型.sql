-- ============================================================
-- PostgreSQL 17  |  02  建表与数据类型
-- 怎样用约束拦住负数金额，又允许尚未填写的字段？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 本课只操作会话临时表。IDENTITY 生成编号，唯一性由主键保证。
CREATE TEMPORARY TABLE demo_receipt (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    amount DECIMAL(8,2) NOT NULL CHECK (amount >= 0),
    note VARCHAR(50),
    received_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO demo_receipt(code,amount) VALUES ('A',12.345),('B',0);
ALTER TABLE demo_receipt ADD COLUMN currency CHAR(3) NOT NULL DEFAULT 'CNY';
SELECT * FROM demo_receipt ORDER BY id;
-- A 的金额按两位小数存为 12.35。DECIMAL(8,2) 的整数部分最多六位。
-- 零金额和未知金额语义不同。CHECK 遇到 NULL 可得到 UNKNOWN，所以还要 NOT NULL。
-- TIMESTAMPTZ 记录时间点，显示时使用当前会话时区，不保存输入的时区名称。

-- 选做：逐条取消注释，观察重复键、CHECK 和非空约束的错误信息。
-- INSERT INTO demo_receipt(code,amount) VALUES ('A',1);
-- INSERT INTO demo_receipt(code,amount) VALUES ('C',-1);
-- INSERT INTO demo_receipt(code,amount) VALUES ('D',NULL);
DROP TABLE demo_receipt;
