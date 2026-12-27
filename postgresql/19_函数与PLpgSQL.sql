-- ============================================================
-- PostgreSQL 17  |  19  函数与PLpgSQL
-- 怎样把订单金额计算封装成可复用的查询，并处理不存在的订单？
-- ============================================================
\set ON_ERROR_STOP on
SET search_path TO learn_shop, pg_catalog;

-- LANGUAGE sql 适合单条查询。STABLE 表示同一条语句内相同参数给出稳定结果。
-- 金额依赖表内容，不能声明 IMMUTABLE。事务回滚会撤销本课创建的函数。
BEGIN;
CREATE FUNCTION demo_order_total(p_id INT) RETURNS NUMERIC
LANGUAGE sql STABLE AS $$
    SELECT SUM(qty*unit_price) FROM learn_shop.order_items WHERE order_id=p_id
$$;
SELECT id,demo_order_total(id) AS amount FROM orders WHERE id IN (101,105) ORDER BY id;

-- 需要分支与异常时可用 PL/pgSQL。RAISE EXCEPTION 让调用方区分不存在和金额为零。
CREATE FUNCTION demo_require_order(p_id INT) RETURNS NUMERIC
LANGUAGE plpgsql STABLE AS $$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM learn_shop.orders WHERE id=p_id) THEN
        RAISE EXCEPTION 'Unknown order %',p_id USING ERRCODE='P0002';
    END IF;
    RETURN COALESCE(learn_shop.demo_order_total(p_id),0);
END;
$$;
SELECT demo_require_order(101); -- 220
-- SELECT demo_require_order(999); -- 选做，错误后回滚
ROLLBACK;
-- 批量报表优先用 GROUP BY。调用方无需循环逐笔请求数据库。
