-- ============================================================
-- MySQL 8.4  |  00  初始化商城数据
-- 在空的练习环境中执行一次。哪些事实应该保存在订单明细里？
-- ============================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS learn_mysql CHARACTER SET utf8mb4;
USE learn_mysql;

-- 只初始化一次。遇到同名表停止，不覆盖原数据。运行每课时单独开连接。
-- 人工给定主键，使两套教程的结果可以逐行对照。金额单位为元，时间统一按 UTC 记。
-- InnoDB 的建表语句会隐式提交。最后四组 INSERT 单独放进事务。
CREATE TABLE customers (
    id INTEGER PRIMARY KEY,
    name VARCHAR(40) NOT NULL,
    city VARCHAR(40),
    email VARCHAR(120) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    title VARCHAR(60) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock INTEGER NOT NULL CHECK (stock >= 0),
    attrs JSON NOT NULL
) ENGINE=InnoDB;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    status VARCHAR(16) NOT NULL CHECK (status IN ('paid','pending','cancelled')),
    created_at DATETIME NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
) ENGINE=InnoDB;
CREATE INDEX ix_customer_time ON orders(customer_id, created_at, id);

-- (订单号, 商品号) 保证同一商品在同一订单只有一行，数量用 qty 表示。
-- price 会随时调整，unit_price 留下购买当时的单价。金额用定点数，避免浮点误差。
CREATE TABLE order_items (
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    qty INTEGER NOT NULL CHECK (qty > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB;
-- MySQL 会为缺少可用索引的外键列建立索引。
START TRANSACTION;
INSERT INTO customers VALUES
    (1,'小林','上海','lin@example.org'), (2,'阿川','成都','chuan@example.org'),
    (3,'小赵','上海','zhao@example.org'), (4,'小周',NULL,'zhou@example.org');
INSERT INTO products VALUES
    (11,'键盘',200,5,'{"color":"black","tags":["office","usb"]}'),
    (12,'鼠标',80,8,'{"color":"white","tags":["office"]}'),
    (13,'数据线',20,30,'{"color":"black","tags":["usb"]}'),
    (14,'支架',100,2,'{"tags":[]}'),
    (15,'台灯',120,0,'{"color":null,"tags":["home"]}');
INSERT INTO orders VALUES
    (101,1,'paid','2026-01-01 09:00:00'),
    (102,2,'paid','2026-01-02 10:00:00'),
    (103,1,'paid','2026-01-02 10:00:00'),
    (104,3,'cancelled','2026-01-03 12:00:00'),
    (105,2,'paid','2026-02-01 00:00:00'),
    (106,3,'pending','2026-02-02 15:00:00');
INSERT INTO order_items VALUES
    (101,11,1,180),(101,13,2,20),(102,12,2,80),(103,12,1,80),
    (104,14,1,100),(105,14,1,100),(105,13,2,20),(106,11,1,200);
COMMIT;

-- 验收基线。4 位顾客、5 件商品、6 笔订单、8 行明细、已支付订单总额 600.00。
SELECT (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM products) AS products,
       (SELECT COUNT(*) FROM orders) AS orders,
       (SELECT COUNT(*) FROM order_items) AS items,
       (SELECT SUM(qty * unit_price) FROM order_items i
        JOIN orders o ON o.id=i.order_id WHERE o.status='paid') AS revenue;
