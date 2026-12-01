-- 第二章实验数据：只新增 mysql_lab 中的 shop_* 表。
-- 第一次初始化执行一次；重复执行会因表已存在停止，不覆盖做过的练习。
-- DDL 会隐式提交；请勿与尚未提交的练习事务混合执行。
CREATE DATABASE IF NOT EXISTS mysql_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE mysql_lab;
SET NAMES utf8mb4;

CREATE TABLE shop_customers (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '客户 ID',
    name VARCHAR(50) NOT NULL COMMENT '客户姓名',
    phone VARCHAR(20) NOT NULL COMMENT '手机号，保留字符串语义',
    city VARCHAR(30) NULL COMMENT '城市，NULL 表示未知，空串表示已填空值',
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '启用状态：0 禁用，1 启用',
    created_at DATETIME(6) NOT NULL COMMENT '注册时间，实验约定北京时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_shop_customer_phone (phone),
    CONSTRAINT chk_shop_customer_enabled CHECK (enabled IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='SQL 课程客户表';

CREATE TABLE shop_products (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '商品 ID',
    name VARCHAR(100) NOT NULL COMMENT '商品名称',
    category VARCHAR(30) NOT NULL COMMENT '商品类别',
    price DECIMAL(10, 2) NOT NULL COMMENT '当前售价，元',
    stock INT UNSIGNED NOT NULL COMMENT '库存数量',
    enabled TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '启用状态：0 下架，1 上架',
    PRIMARY KEY (id),
    CONSTRAINT chk_shop_product_price CHECK (price >= 0),
    CONSTRAINT chk_shop_product_enabled CHECK (enabled IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='SQL 课程商品表';

CREATE TABLE shop_orders (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '订单 ID',
    order_no VARCHAR(32) NOT NULL COMMENT '订单号',
    customer_id BIGINT UNSIGNED NOT NULL COMMENT '客户 ID',
    status VARCHAR(16) NOT NULL COMMENT '状态：pending 待支付，paid 已支付，cancelled 已取消，refunded 已退款',
    total_amount DECIMAL(12, 2) NOT NULL COMMENT '下单金额，等于明细金额总和',
    remark VARCHAR(200) NULL COMMENT '备注，NULL 与空字符串分别保留',
    created_at DATETIME(6) NOT NULL COMMENT '下单时间，实验约定北京时间',
    paid_at DATETIME(6) NULL COMMENT '支付时间，未支付为 NULL',
    PRIMARY KEY (id),
    UNIQUE KEY uk_shop_order_no (order_no),
    CONSTRAINT fk_shop_order_customer FOREIGN KEY (customer_id) REFERENCES shop_customers(id),
    CONSTRAINT chk_shop_order_status CHECK (status IN ('pending', 'paid', 'cancelled', 'refunded')),
    CONSTRAINT chk_shop_order_amount CHECK (total_amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='SQL 课程订单表';

CREATE TABLE shop_order_items (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '订单明细 ID',
    order_id BIGINT UNSIGNED NOT NULL COMMENT '订单 ID',
    product_id BIGINT UNSIGNED NOT NULL COMMENT '商品 ID',
    quantity SMALLINT UNSIGNED NOT NULL COMMENT '购买数量',
    unit_price DECIMAL(10, 2) NOT NULL COMMENT '下单时单价快照，元',
    PRIMARY KEY (id),
    UNIQUE KEY uk_shop_order_product (order_id, product_id),
    CONSTRAINT fk_shop_item_order FOREIGN KEY (order_id) REFERENCES shop_orders(id),
    CONSTRAINT fk_shop_item_product FOREIGN KEY (product_id) REFERENCES shop_products(id),
    CONSTRAINT chk_shop_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_shop_item_price CHECK (unit_price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='SQL 课程订单明细表';

CREATE TABLE shop_payments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '支付尝试 ID',
    order_id BIGINT UNSIGNED NOT NULL COMMENT '订单 ID，允许失败后重试',
    status VARCHAR(16) NOT NULL COMMENT '支付结果：success 成功，failed 失败',
    amount DECIMAL(12, 2) NOT NULL COMMENT '本次支付尝试金额，元',
    created_at DATETIME(6) NOT NULL COMMENT '支付尝试时间，实验约定北京时间',
    PRIMARY KEY (id),
    CONSTRAINT fk_shop_payment_order FOREIGN KEY (order_id) REFERENCES shop_orders(id),
    CONSTRAINT chk_shop_payment_status CHECK (status IN ('success', 'failed')),
    CONSTRAINT chk_shop_payment_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='SQL 课程支付尝试表';

START TRANSACTION;
INSERT INTO shop_customers (id, name, phone, city, enabled, created_at) VALUES
(1, '张三', '13800000001', '北京', 1, '2026-11-01 09:00:00'),
(2, '李四', '13800000002', '上海', 1, '2026-11-02 09:00:00'),
(3, '王五', '13800000003', '北京', 1, '2026-11-03 09:00:00'),
(4, '赵六', '13800000004', NULL, 1, '2026-11-04 09:00:00'),
(5, '钱七', '13800000005', '广州', 0, '2026-11-05 09:00:00'),
(6, '孙八', '13800000006', '深圳', 1, '2026-11-06 09:00:00'),
(7, '周九', '13800000007', '', 1, '2026-11-07 09:00:00'),
(8, '吴十', '13800000008', '杭州', 1, '2026-11-08 09:00:00');

INSERT INTO shop_products (id, name, category, price, stock, enabled) VALUES
(1, '机械键盘', '数码', 299.00, 20, 1),
(2, '无线鼠标', '数码', 99.00, 50, 1),
(3, 'SQL 入门书', '图书', 59.90, 100, 1),
(4, '保温杯', '日用', 79.00, 0, 1),
(5, '笔记本', '文具', 15.50, 200, 1),
(6, '旧款耳机', '数码', 199.00, 5, 0);

INSERT INTO shop_orders (id, order_no, customer_id, status, total_amount, remark, created_at, paid_at) VALUES
(1, 'O20261120001', 1, 'paid', 398.00, NULL, '2026-11-20 10:00:00', '2026-11-20 10:05:00'),
(2, 'O20261120002', 2, 'paid', 119.80, '', '2026-11-20 10:00:00', '2026-11-20 10:06:00'),
(3, 'O20261121001', 1, 'pending', 79.00, '工作日送达', '2026-11-21 11:00:00', NULL),
(4, 'O20261121002', 3, 'cancelled', 99.00, NULL, '2026-11-21 12:00:00', NULL),
(5, 'O20261122001', 4, 'paid', 90.90, '请开发票', '2026-11-22 09:00:00', '2026-11-22 09:10:00'),
(6, 'O20261122002', 2, 'refunded', 299.00, '已退款', '2026-11-22 10:00:00', '2026-11-22 10:05:00'),
(7, 'O20261123001', 3, 'paid', 178.00, NULL, '2026-11-23 08:00:00', '2026-11-23 08:05:00'),
(8, 'O20261123002', 5, 'cancelled', 31.00, '', '2026-11-23 08:00:00', NULL),
(9, 'O20261124001', 1, 'paid', 358.90, '加急', '2026-11-24 00:00:00', '2026-11-24 00:01:00'),
(10, 'O20261124002', 4, 'pending', 198.00, NULL, '2026-11-24 23:59:59.500000', NULL),
(11, 'O20261125001', 6, 'paid', 115.50, NULL, '2026-11-25 00:00:00', '2026-11-25 00:10:00'),
(12, 'O20261125002', 2, 'paid', 99.00, '', '2026-11-25 18:00:00', '2026-11-25 18:03:00');

INSERT INTO shop_order_items (id, order_id, product_id, quantity, unit_price) VALUES
(1,1,1,1,299.00),(2,1,2,1,99.00),(3,2,3,2,59.90),
(4,3,4,1,79.00),(5,4,2,1,99.00),(6,5,3,1,59.90),
(7,5,5,2,15.50),(8,6,1,1,299.00),(9,7,2,1,99.00),
(10,7,4,1,79.00),(11,8,5,2,15.50),(12,9,1,1,299.00),
(13,9,3,1,59.90),(14,10,2,2,99.00),(15,11,2,1,99.00),
(16,11,5,1,16.50),(17,12,2,1,99.00);

-- 商品 5 的当前价为15.50，订单11历史成交价16.50：用于理解价格快照。
INSERT INTO shop_payments (id, order_id, status, amount, created_at) VALUES
(1,1,'success',398.00,'2026-11-20 10:05:00'),
(2,2,'failed',119.80,'2026-11-20 10:02:00'),
(3,2,'success',119.80,'2026-11-20 10:06:00'),
(4,5,'success',90.90,'2026-11-22 09:10:00'),
(5,6,'success',299.00,'2026-11-22 10:05:00'),
(6,7,'success',178.00,'2026-11-23 08:05:00'),
(7,9,'failed',358.90,'2026-11-24 00:00:10'),
(8,9,'success',358.90,'2026-11-24 00:01:00'),
(9,10,'failed',198.00,'2026-11-24 23:59:59.600000'),
(10,11,'success',115.50,'2026-11-25 00:10:00'),
(11,12,'success',99.00,'2026-11-25 18:03:00');
COMMIT;
