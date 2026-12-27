-- ============================================================
-- MySQL 8.4  |  23  全文索引与布尔检索
-- 如何查找同时包含两个词的文档，为什么全文检索不等于子串匹配？
-- ============================================================
SET NAMES utf8mb4;
USE learn_mysql;

-- 使用英文样本固定分词边界。InnoDB 全文检索需要看到已提交的内容。
CREATE TABLE demo_docs (
    id INT PRIMARY KEY, body TEXT NOT NULL, FULLTEXT INDEX ft_body(body)
) ENGINE=InnoDB;
INSERT INTO demo_docs VALUES (1,'database index tuning'),(2,'database backup guide'),
    (3,'search index guide'),(4,'indexing tutorial');
COMMIT;
SELECT id,body FROM demo_docs
WHERE MATCH(body) AGAINST('+database +index' IN BOOLEAN MODE); -- 1
SELECT id,body FROM demo_docs
WHERE MATCH(body) AGAINST('+database -backup' IN BOOLEAN MODE); -- 1

-- 对照：LIKE 能匹配 indexing 中的 index，默认全文分词把它们看作不同词项。
SELECT id FROM demo_docs WHERE body LIKE '%index%' ORDER BY id; -- 1、3、4
SELECT id FROM demo_docs WHERE MATCH(body) AGAINST('index' IN BOOLEAN MODE) ORDER BY id;
SHOW VARIABLES LIKE 'innodb_ft_min_token_size';
-- 停用词、最小词长和解析器都会影响结果。连续中文可另行实验 WITH PARSER ngram。
DROP TABLE demo_docs;
