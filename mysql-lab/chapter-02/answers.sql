-- 分题参考答案。写操作均ROLLBACK，先学对应小节再逐题执行。
USE mysql_lab;
SET NAMES utf8mb4;

-- Q01 [A 单表查询] 查询全部客户的ID、姓名、城市，按ID升序。
-- 核对：8行；显式字段与排序。
SELECT id, name, city FROM shop_customers ORDER BY id;

-- Q02 [A 单表查询] 查询启用的北京客户，显示姓名和手机号。
-- 核对：客户1、3。
SELECT id,name,phone FROM shop_customers WHERE enabled=1 AND city='北京' ORDER BY id;

-- Q03 [A 单表查询] 查询启用且城市是北京或上海的客户，先用OR再用IN。
-- 核对：1、2、3；AND优先于OR，明确括号。
SELECT id,name,city FROM shop_customers WHERE enabled=1 AND (city='北京' OR city='上海') ORDER BY id;
SELECT id,name,city FROM shop_customers WHERE enabled=1 AND city IN ('北京','上海') ORDER BY id;

-- Q04 [A 单表查询] 查售价至少50元、不足100元，有库存的上架商品，价格倒序。
-- 核对：商品2、3。
SELECT id,name,price,stock FROM shop_products WHERE enabled=1 AND price>=50 AND price<100 AND stock>0 ORDER BY price DESC,id;

-- Q05 [A 单表查询] 查询姓张的客户。
-- 核对：客户1；%任意长度，_单字符。
SELECT id,name FROM shop_customers WHERE name LIKE '张%' ORDER BY id;

-- Q06 [A 单表查询] 分别找城市为NULL与空字符串的客户。
-- 核对：NULL为4，空串为7；不能写 = NULL。
SELECT id,name,city FROM shop_customers WHERE city IS NULL ORDER BY id;
SELECT id,name,city FROM shop_customers WHERE city='' ORDER BY id;

-- Q07 [A 单表查询] 查询备注非NULL且非空字符串的订单。
-- 核对：订单3、5、6、9。
SELECT id,remark FROM shop_orders WHERE remark IS NOT NULL AND remark<>'' ORDER BY id;

-- Q08 [A 单表查询] 查询11月24日整天订单，包括微秒边界。
-- 核对：订单9、10，后者23:59:59.500000不能遗漏。
SELECT id,created_at FROM shop_orders WHERE created_at>='2026-11-24 00:00:00' AND created_at<'2026-11-25 00:00:00' ORDER BY created_at,id;

-- Q09 [A 单表查询] 查最新3单，时间相同按ID倒序。
-- 核对：12、11、10。
SELECT id,order_no,created_at FROM shop_orders ORDER BY created_at DESC,id DESC LIMIT 3;

-- Q10 [A 单表查询] 每页3条，查上述排序第2页。
-- 核对：9、8、7；offset=(pageNo-1)*pageSize。
SELECT id,order_no,created_at FROM shop_orders ORDER BY created_at DESC,id DESC LIMIT 3 OFFSET 3;

-- Q11 [A 单表查询] 去重查询非NULL且非空字符串的城市。
-- 核对：5个城市，排序由排序规则决定。
SELECT DISTINCT city FROM shop_customers WHERE city IS NOT NULL AND city<>'' ORDER BY city;

-- Q12 [B 数据类型体验] 查看客户、商品和订单字段类型及注释。
-- 核对：BIGINT UNSIGNED、VARCHAR、DECIMAL、TINYINT、DATETIME(6)；DDL认识即可。
SHOW FULL COLUMNS FROM shop_customers;
SHOW FULL COLUMNS FROM shop_products;
SHOW FULL COLUMNS FROM shop_orders;

-- Q13 [B 数据类型体验] 查看手机号长度、城市字符数与字节数，用COALESCE展示NULL。
-- 核对：COALESCE不替换空串；字符不等于字节；手机号不参与算术。
SELECT id,phone,CHAR_LENGTH(phone) AS phone_chars,city,CHAR_LENGTH(city) AS city_chars,LENGTH(city) AS city_bytes,COALESCE(city,'未知') AS display_city FROM shop_customers ORDER BY id;

-- Q14 [B 数据类型体验] 对比DECIMAL加法与近似浮点比较。
-- 核对：0.30、1、0；格式化显示不代表内部精度。
SELECT CAST(0.1 AS DECIMAL(10,2))+CAST(0.2 AS DECIMAL(10,2)) AS decimal_sum, (CAST(0.1 AS DECIMAL(10,2))+CAST(0.2 AS DECIMAL(10,2))=CAST(0.3 AS DECIMAL(10,2))) AS decimal_equal, (0.1e0+0.2e0=0.3e0) AS double_equal;

-- Q15 [B 数据类型体验] 查看微秒与会话时区；认识DATETIME与TIMESTAMP差异。
-- 核对：订单10微秒500000；DATETIME本身不自动保存或转换时区；本章约定北京时间字面量。
SELECT id,created_at,DATE(created_at) AS order_date,MICROSECOND(created_at) AS micros FROM shop_orders WHERE id IN (9,10,11) ORDER BY id;
SELECT @@session.time_zone AS session_time_zone,@@system_time_zone AS system_time_zone;

-- Q16 [C 新增更新删除] 新增测试客户，获取自增ID，核对后回滚。
-- 核对：回滚后消失，自增ID可能出现空洞。
START TRANSACTION;
INSERT INTO shop_customers(name,phone,city,enabled,created_at) VALUES('练习客户','13999990001','南京',1,'2026-11-30 09:00:00');
SET @new_id=LAST_INSERT_ID();
SELECT id,name,phone FROM shop_customers WHERE id=@new_id;
ROLLBACK;

-- Q17 [C 新增更新删除] 一次新增两位客户，城市分别NULL和空串，回滚。
-- 核对：2行；INSERT指定列名。
START TRANSACTION;
INSERT INTO shop_customers(name,phone,city,enabled,created_at) VALUES('练习甲','13999990002',NULL,1,'2026-11-30 09:00:00'),('练习乙','13999990003','',1,'2026-11-30 09:00:00');
SELECT name,phone,city FROM shop_customers WHERE phone IN ('13999990002','13999990003') ORDER BY phone;
ROLLBACK;

-- Q18 [C 新增更新删除] 修改客户4城市为杭州，先查后改、核对并回滚。
-- 核对：1行；ROW_COUNT紧接DML，驱动可能配置匹配/实际改动的不同口径。
START TRANSACTION;
SELECT id,name,city FROM shop_customers WHERE id=4;
UPDATE shop_customers SET city='杭州' WHERE id=4;
SELECT ROW_COUNT() AS changed_rows;
SELECT id,name,city FROM shop_customers WHERE id=4;
ROLLBACK;

-- Q19 [C 新增更新删除] 有库存的上架数码商品涨价10%，保留两位小数，回滚。
-- 核对：商品1=328.90、2=108.90；历史订单单价不变。
START TRANSACTION;
SELECT id,price FROM shop_products WHERE category='数码' AND enabled=1 AND stock>0;
UPDATE shop_products SET price=ROUND(price*1.10,2) WHERE category='数码' AND enabled=1 AND stock>0;
SELECT id,price FROM shop_products WHERE id IN (1,2) ORDER BY id;
ROLLBACK;

-- Q20 [C 新增更新删除] 将未知或空串城市统一改为待补充，回滚。
-- 核对：客户4、7；其他城市不变。
START TRANSACTION;
UPDATE shop_customers SET city='待补充' WHERE city IS NULL OR city='';
SELECT id,city FROM shop_customers WHERE id IN (4,7) ORDER BY id;
ROLLBACK;

-- Q21 [C 新增更新删除] 购买商品1三件，库存足够才原子扣减，回滚。
-- 核对：影响1行，库存17；并发原理第五章深入。
START TRANSACTION;
UPDATE shop_products SET stock=stock-3 WHERE id=1 AND enabled=1 AND stock>=3;
SELECT ROW_COUNT() AS changed_rows;
SELECT id,stock FROM shop_products WHERE id=1;
ROLLBACK;

-- Q22 [C 新增更新删除] 尝试购买无库存的商品4一件，检查行数，回滚。
-- 核对：影响0行、库存0。
START TRANSACTION;
UPDATE shop_products SET stock=stock-1 WHERE id=4 AND enabled=1 AND stock>=1;
SELECT ROW_COUNT() AS changed_rows;
SELECT id,stock FROM shop_products WHERE id=4;
ROLLBACK;

-- Q23 [C 新增更新删除] CASE按ID批量设置不同商品价格，回滚。
-- 核对：1=289、2=89；CASE不代表可以省WHERE。
START TRANSACTION;
UPDATE shop_products SET price=CASE id WHEN 1 THEN 289.00 WHEN 2 THEN 89.00 ELSE price END WHERE id IN (1,2);
SELECT id,price FROM shop_products WHERE id IN (1,2) ORDER BY id;
ROLLBACK;

-- Q24 [C 新增更新删除] 新增无订单测试客户后删除，核对并回滚。
-- 核对：删1、剩0；直接删除被订单引用客户会受外键阻止，错误另行演示。
START TRANSACTION;
INSERT INTO shop_customers(name,phone,enabled,created_at) VALUES('待删除','13999990004',1,'2026-11-30 09:00:00');
SELECT id,name FROM shop_customers WHERE phone='13999990004';
DELETE FROM shop_customers WHERE phone='13999990004';
SELECT ROW_COUNT() AS deleted_rows;
SELECT COUNT(*) AS remaining FROM shop_customers WHERE phone='13999990004';
ROLLBACK;

-- Q25 [C 新增更新删除] 订单3仅在pending时可取消，重复操作并观察影响行数，回滚。
-- 核对：第一次1、第二次0。
START TRANSACTION;
UPDATE shop_orders SET status='cancelled' WHERE id=3 AND status='pending';
SELECT ROW_COUNT() AS first_change;
UPDATE shop_orders SET status='cancelled' WHERE id=3 AND status='pending';
SELECT ROW_COUNT() AS second_change;
ROLLBACK;

-- Q26 [D 分组与统计] 统计总订单、非NULL备注、不同下单客户数。
-- 核对：12、7、6；COUNT(col)数空串但不数NULL；7个非NULL备注包含3个空串。
SELECT COUNT(*) AS order_count,COUNT(remark) AS nonnull_remarks,COUNT(DISTINCT customer_id) AS customer_count FROM shop_orders;

-- Q27 [D 分组与统计] 按状态统计订单数和金额。
-- 核对：paid 7/1360.10；pending 2/277；cancelled 2/130；refunded 1/299。
SELECT status,COUNT(*) AS order_count,SUM(total_amount) AS amount FROM shop_orders GROUP BY status ORDER BY status;

-- Q28 [D 分组与统计] 按客户汇总当前paid订单金额和笔数。
-- 核对：客户1=756.90、2=218.80、3=178、6=115.50、4=90.90。
SELECT customer_id,COUNT(*) AS paid_count,SUM(total_amount) AS paid_amount FROM shop_orders WHERE status='paid' GROUP BY customer_id ORDER BY paid_amount DESC,customer_id;

-- Q29 [D 分组与统计] 找paid总金额超过200元的客户。
-- 核对：客户1、2；WHERE过滤行，HAVING过滤组。
SELECT customer_id,SUM(total_amount) AS paid_amount FROM shop_orders WHERE status='paid' GROUP BY customer_id HAVING SUM(total_amount)>200 ORDER BY paid_amount DESC,customer_id;

-- Q30 [D 分组与统计] 按下单日期统计当前paid订单数和金额。
-- 核对：11-20=517.80、22=90.90、23=178、24=358.90、25=214.50；无订单日不自动补0。
SELECT DATE(created_at) AS day,COUNT(*) AS paid_count,SUM(total_amount) AS amount FROM shop_orders WHERE status='paid' GROUP BY DATE(created_at) ORDER BY day;

-- Q31 [D 分组与统计] 一条SQL统计总数、paid数、pending数、paid金额和paid比例。
-- 核对：12、7、2、1360.10、58.33；NULLIF防除0。
SELECT COUNT(*) AS total_count,SUM(CASE WHEN status='paid' THEN 1 ELSE 0 END) AS paid_count,SUM(CASE WHEN status='pending' THEN 1 ELSE 0 END) AS pending_count,SUM(CASE WHEN status='paid' THEN total_amount ELSE 0 END) AS paid_amount,ROUND(100.0*SUM(CASE WHEN status='paid' THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0),2) AS paid_percent FROM shop_orders;

-- Q32 [D 分组与统计] 统计paid订单总额、均值、最小、最大值。
-- 核对：1360.10、194.30、90.90、398。
SELECT SUM(total_amount) AS total,ROUND(AVG(total_amount),2) AS average,MIN(total_amount) AS minimum,MAX(total_amount) AS maximum FROM shop_orders WHERE status='paid';

-- Q33 [D 分组与统计] 无匹配数据时观察COUNT、SUM和COALESCE。
-- 核对：0、NULL、0；无GROUP BY聚合返回1行，分组无匹配返回0行。
SELECT COUNT(*) AS count_rows,SUM(total_amount) AS raw_sum,COALESCE(SUM(total_amount),0) AS display_sum FROM shop_orders WHERE id<0;

-- Q34 [E 多表查询] 订单列表带客户姓名、城市、状态、金额。
-- 核对：12行；理解别名和ON。
SELECT o.id,o.order_no,c.name AS customer_name,c.city,o.status,o.total_amount FROM shop_orders AS o JOIN shop_customers AS c ON c.id=o.customer_id ORDER BY o.id;

-- Q35 [E 多表查询] 查订单1的客户、商品、数量、历史单价和小计。
-- 核对：2行，299、99；历史金额不能用商品现价。
SELECT o.order_no,c.name AS customer_name,p.name AS product_name,i.quantity,i.unit_price,i.quantity*i.unit_price AS line_amount FROM shop_orders AS o JOIN shop_customers AS c ON c.id=o.customer_id JOIN shop_order_items AS i ON i.order_id=o.id JOIN shop_products AS p ON p.id=i.product_id WHERE o.id=1 ORDER BY i.id;

-- Q36 [E 多表查询] 列出所有客户及订单数量，包括0单客户。
-- 核对：8行，7、8为0；COUNT(*)会把LEFT JOIN保留行数成1。
SELECT c.id,c.name,COUNT(o.id) AS order_count FROM shop_customers AS c LEFT JOIN shop_orders AS o ON o.customer_id=c.id GROUP BY c.id,c.name ORDER BY c.id;

-- Q37 [E 多表查询] 查从未下单客户，用LEFT JOIN。
-- 核对：7、8；用不可空主键判断未匹配。
SELECT c.id,c.name FROM shop_customers AS c LEFT JOIN shop_orders AS o ON o.customer_id=c.id WHERE o.id IS NULL ORDER BY c.id;

-- Q38 [E 多表查询] 保留全部客户，仅统计当前paid笔数与金额。
-- 核对：8行，5、7、8为0；paid条件放ON，比较放WHERE后的差异。
SELECT c.id,c.name,COUNT(o.id) AS paid_count,COALESCE(SUM(o.total_amount),0) AS paid_amount FROM shop_customers AS c LEFT JOIN shop_orders AS o ON o.customer_id=c.id AND o.status='paid' GROUP BY c.id,c.name ORDER BY c.id;

-- Q39 [E 多表查询] 按商品统计paid订单销量和历史成交额。
-- 核对：商品1=598、2=396、3=239.60、4=79、5=47.50。
SELECT p.id,p.name,SUM(i.quantity) AS units,SUM(i.quantity*i.unit_price) AS amount FROM shop_order_items AS i JOIN shop_orders AS o ON o.id=i.order_id JOIN shop_products AS p ON p.id=i.product_id WHERE o.status='paid' GROUP BY p.id,p.name ORDER BY amount DESC,p.id;

-- Q40 [E 多表查询] 保留全部商品，包括未售出商品，统计paid销量。
-- 核对：6行，商品6销量0；先聚合再关联。
SELECT p.id,p.name,COALESCE(s.units,0) AS paid_units FROM shop_products AS p LEFT JOIN (SELECT i.product_id,SUM(i.quantity) AS units FROM shop_order_items AS i JOIN shop_orders AS o ON o.id=i.order_id WHERE o.status='paid' GROUP BY i.product_id) AS s ON s.product_id=p.id ORDER BY p.id;

-- Q41 [E 多表查询] 订单2关联明细及支付尝试，观察行放大与错误汇总。
-- 核对：1明细×2支付=2行，错误金额239.60；SUM(DISTINCT金额)不是通用修复。
SELECT o.id,i.id AS item_id,p.id AS payment_id,p.status FROM shop_orders AS o JOIN shop_order_items AS i ON i.order_id=o.id JOIN shop_payments AS p ON p.order_id=o.id WHERE o.id=2 ORDER BY i.id,p.id;
SELECT o.id,SUM(o.total_amount) AS wrong_amount FROM shop_orders AS o JOIN shop_order_items AS i ON i.order_id=o.id JOIN shop_payments AS p ON p.order_id=o.id WHERE o.id=2 GROUP BY o.id;

-- Q42 [E 多表查询] 每订单一行，显示明细总额、支付次数及成功支付流水金额。
-- 核对：12行，订单2尝试2次、成功119.80；历史成功支付不等于扣退款后的净收入。
SELECT o.id,o.total_amount,i.item_amount,COALESCE(p.attempts,0) AS attempts,COALESCE(p.success_amount,0) AS success_amount FROM shop_orders AS o LEFT JOIN (SELECT order_id,SUM(quantity*unit_price) AS item_amount FROM shop_order_items GROUP BY order_id) AS i ON i.order_id=o.id LEFT JOIN (SELECT order_id,COUNT(*) AS attempts,SUM(CASE WHEN status='success' THEN amount ELSE 0 END) AS success_amount FROM shop_payments GROUP BY order_id) AS p ON p.order_id=o.id ORDER BY o.id;

-- Q43 [F 子查询与综合] 用NOT EXISTS查从未下单客户。
-- 核对：7、8，与LEFT JOIN对照。
SELECT c.id,c.name FROM shop_customers AS c WHERE NOT EXISTS(SELECT 1 FROM shop_orders AS o WHERE o.customer_id=c.id) ORDER BY c.id;

-- Q44 [F 子查询与综合] 查买过SQL入门书且订单当前paid的客户，每人一行。
-- 核对：1、2、4；EXISTS不放大外层客户行。
SELECT c.id,c.name FROM shop_customers AS c WHERE EXISTS(SELECT 1 FROM shop_orders AS o JOIN shop_order_items AS i ON i.order_id=o.id WHERE o.customer_id=c.id AND o.status='paid' AND i.product_id=3) ORDER BY c.id;

-- Q45 [F 子查询与综合] 查高于paid订单平均金额的paid订单。
-- 核对：订单1、9。
SELECT id,total_amount FROM shop_orders WHERE status='paid' AND total_amount>(SELECT AVG(total_amount) FROM shop_orders WHERE status='paid') ORDER BY total_amount DESC,id;

-- Q46 [F 子查询与综合] 查下过单但从无当前paid订单的客户。
-- 核对：客户5；不是从未下单。
SELECT c.id,c.name FROM shop_customers AS c WHERE EXISTS(SELECT 1 FROM shop_orders AS o WHERE o.customer_id=c.id) AND NOT EXISTS(SELECT 1 FROM shop_orders AS o WHERE o.customer_id=c.id AND o.status='paid') ORDER BY c.id;

-- Q47 [F 子查询与综合] 查支付失败过但从未成功支付的订单。
-- 核对：订单10；订单2、9后来成功了。
SELECT o.id,o.status FROM shop_orders AS o WHERE EXISTS(SELECT 1 FROM shop_payments AS p WHERE p.order_id=o.id AND p.status='failed') AND NOT EXISTS(SELECT 1 FROM shop_payments AS p WHERE p.order_id=o.id AND p.status='success') ORDER BY o.id;

-- Q48 [F 子查询与综合] 用ROW_NUMBER查每位有订单客户的最新一单，时间相同按ID大者。
-- 核对：客户1→9、2→12、3→7、4→10、5→8、6→11。
WITH ranked AS (SELECT id,customer_id,created_at,ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY created_at DESC,id DESC) AS rn FROM shop_orders) SELECT id,customer_id,created_at FROM ranked WHERE rn=1 ORDER BY customer_id;

-- Q49 [F 子查询与综合] 每个类别取paid成交额最高1件商品，同额按商品ID小者。
-- 核对：数码机械键盘、图书SQL入门书、日用保温杯、文具笔记本；无销售类别不出现。
WITH sales AS (SELECT p.id,p.name,p.category,SUM(i.quantity*i.unit_price) AS amount FROM shop_order_items AS i JOIN shop_orders AS o ON o.id=i.order_id JOIN shop_products AS p ON p.id=i.product_id WHERE o.status='paid' GROUP BY p.id,p.name,p.category), ranked AS (SELECT *,ROW_NUMBER() OVER(PARTITION BY category ORDER BY amount DESC,id) AS rn FROM sales) SELECT id,name,category,amount FROM ranked WHERE rn=1 ORDER BY category;

-- Q50 [F 子查询与综合] 按下单日汇总paid金额并计算累计金额。
-- 核对：累计最终1360.10，无订单日不自动补0。
WITH daily AS (SELECT DATE(created_at) AS day,SUM(total_amount) AS amount FROM shop_orders WHERE status='paid' GROUP BY DATE(created_at)) SELECT day,amount,SUM(amount) OVER(ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_amount FROM daily ORDER BY day;

-- Q51 [F 子查询与综合] 按paid总金额查询客户前3名并显示姓名。
-- 核对：张三756.90、李四218.80、王五178。
SELECT c.id,c.name,SUM(o.total_amount) AS amount FROM shop_customers AS c JOIN shop_orders AS o ON o.customer_id=c.id WHERE o.status='paid' GROUP BY c.id,c.name ORDER BY amount DESC,c.id LIMIT 3;

-- Q52 [F 子查询与综合] 找订单头金额与明细金额不一致的订单。
-- 核对：初始0行；可事务内改订单头金额制造异常再回滚。
SELECT o.id,o.total_amount,COALESCE(i.amount,0) AS item_amount FROM shop_orders AS o LEFT JOIN (SELECT order_id,SUM(quantity*unit_price) AS amount FROM shop_order_items GROUP BY order_id) AS i ON i.order_id=o.id WHERE o.total_amount<>COALESCE(i.amount,0) ORDER BY o.id;

-- Q53 [F 子查询与综合] UNION ALL合并从未下单、下过单但无paid两类客户，标记原因。
-- 核对：5、7、8；本题两组互斥，UNION去重而UNION ALL保留重复。
SELECT c.id,c.name,'从未下单' AS reason FROM shop_customers AS c WHERE NOT EXISTS(SELECT 1 FROM shop_orders AS o WHERE o.customer_id=c.id) UNION ALL SELECT c.id,c.name,'下单但无paid' AS reason FROM shop_customers AS c WHERE EXISTS(SELECT 1 FROM shop_orders AS o WHERE o.customer_id=c.id) AND NOT EXISTS(SELECT 1 FROM shop_orders AS o WHERE o.customer_id=c.id AND o.status='paid') ORDER BY id;
