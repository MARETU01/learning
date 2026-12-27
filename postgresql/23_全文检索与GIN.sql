-- ============================================================
-- PostgreSQL 17  |  23  全文检索与GIN
-- 如何查找同时包含两个词的文档，为什么全文检索不等于子串匹配？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- 显式指定分词配置以避免依赖实例的默认语言。
BEGIN;
CREATE TEMP TABLE demo_docs (
    id INT PRIMARY KEY, body TEXT NOT NULL,
    terms TSVECTOR GENERATED ALWAYS AS (to_tsvector('english',body)) STORED
);
INSERT INTO demo_docs(id,body) VALUES (1,'database index tuning'),(2,'database backup guide'),
    (3,'search index guide'),(4,'indexing tutorial');
CREATE INDEX demo_terms ON demo_docs USING gin(terms);
SELECT id,terms FROM demo_docs ORDER BY id;
-- 查看原词经过词干化、去停用词后的词项和位置。对比 simple 词典的结果。
SELECT to_tsvector('simple','the index indexing'),to_tsvector('english','the index indexing');
SELECT id,body FROM demo_docs WHERE terms @@ plainto_tsquery('english','database index');
-- 命中 1。用户输入短语和排除词时，可用 websearch_to_tsquery。
WITH query AS (SELECT websearch_to_tsquery('english','"database index" -backup') AS q)
SELECT id,ts_rank(terms,q) AS score FROM demo_docs CROSS JOIN query
WHERE terms @@ q ORDER BY score DESC,id;
ROLLBACK;
-- GIN 用于缩小候选集合，排序还需计算相关度。英文词典不能直接解决中文分词问题。
