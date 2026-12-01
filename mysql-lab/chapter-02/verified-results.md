# 第二章参考答案实测结果

执行时间：2026-12-01 17:21:51（Asia/Shanghai）。MySQL 8.4.13。
验证数据库：`mysql_lab_verify_e523cd9249`。题目数据来自 init.sql。
以下为教师验证，不代表学习者已完成；Q16—Q25 写操作检查后回滚。
自增序号不保证连续，重复验证时新增客户的 ID 可能变化。
下方列分隔符显示为反斜杠加 t，以保留空字符串列。

## Q01 查询全部客户的ID、姓名、城市，按ID升序。

8行；显式字段与排序。

```text
id\tname\tcity
1\t张三\t北京
2\t李四\t上海
3\t王五\t北京
4\t赵六\tNULL
5\t钱七\t广州
6\t孙八\t深圳
7\t周九\t
8\t吴十\t杭州
```

## Q02 查询启用的北京客户，显示姓名和手机号。

客户1、3。

```text
id\tname\tphone
1\t张三\t13800000001
3\t王五\t13800000003
```

## Q03 查询启用且城市是北京或上海的客户，先用OR再用IN。

1、2、3；AND优先于OR，明确括号。

```text
id\tname\tcity
1\t张三\t北京
2\t李四\t上海
3\t王五\t北京
id\tname\tcity
1\t张三\t北京
2\t李四\t上海
3\t王五\t北京
```

## Q04 查售价至少50元、不足100元，有库存的上架商品，价格倒序。

商品2、3。

```text
id\tname\tprice\tstock
2\t无线鼠标\t99.00\t50
3\tSQL 入门书\t59.90\t100
```

## Q05 查询姓张的客户。

客户1；%任意长度，_单字符。

```text
id\tname
1\t张三
```

## Q06 分别找城市为NULL与空字符串的客户。

NULL为4，空串为7；不能写 = NULL。

```text
id\tname\tcity
4\t赵六\tNULL
id\tname\tcity
7\t周九
```

## Q07 查询备注非NULL且非空字符串的订单。

订单3、5、6、9。

```text
id\tremark
3\t工作日送达
5\t请开发票
6\t已退款
9\t加急
```

## Q08 查询11月24日整天订单，包括微秒边界。

订单9、10，后者23:59:59.500000不能遗漏。

```text
id\tcreated_at
9\t2026-11-24 00:00:00.000000
10\t2026-11-24 23:59:59.500000
```

## Q09 查最新3单，时间相同按ID倒序。

12、11、10。

```text
id\torder_no\tcreated_at
12\tO20261125002\t2026-11-25 18:00:00.000000
11\tO20261125001\t2026-11-25 00:00:00.000000
10\tO20261124002\t2026-11-24 23:59:59.500000
```

## Q10 每页3条，查上述排序第2页。

9、8、7；offset=(pageNo-1)*pageSize。

```text
id\torder_no\tcreated_at
9\tO20261124001\t2026-11-24 00:00:00.000000
8\tO20261123002\t2026-11-23 08:00:00.000000
7\tO20261123001\t2026-11-23 08:00:00.000000
```

## Q11 去重查询非NULL且非空字符串的城市。

5个城市，排序由排序规则决定。

```text
city
上海
北京
广州
杭州
深圳
```

## Q12 查看客户、商品和订单字段类型及注释。

BIGINT UNSIGNED、VARCHAR、DECIMAL、TINYINT、DATETIME(6)；DDL认识即可。

```text
Field\tType\tCollation\tNull\tKey\tDefault\tExtra\tPrivileges\tComment
id\tbigint unsigned\tNULL\tNO\tPRI\tNULL\tauto_increment\tselect,insert,update,references\t客户 ID
name\tvarchar(50)\tutf8mb4_0900_ai_ci\tNO\t\tNULL\t\tselect,insert,update,references\t客户姓名
phone\tvarchar(20)\tutf8mb4_0900_ai_ci\tNO\tUNI\tNULL\t\tselect,insert,update,references\t手机号，保留字符串语义
city\tvarchar(30)\tutf8mb4_0900_ai_ci\tYES\t\tNULL\t\tselect,insert,update,references\t城市，NULL 表示未知，空串表示已填空值
enabled\ttinyint unsigned\tNULL\tNO\t\t1\t\tselect,insert,update,references\t启用状态：0 禁用，1 启用
created_at\tdatetime(6)\tNULL\tNO\t\tNULL\t\tselect,insert,update,references\t注册时间，实验约定北京时间
Field\tType\tCollation\tNull\tKey\tDefault\tExtra\tPrivileges\tComment
id\tbigint unsigned\tNULL\tNO\tPRI\tNULL\tauto_increment\tselect,insert,update,references\t商品 ID
name\tvarchar(100)\tutf8mb4_0900_ai_ci\tNO\t\tNULL\t\tselect,insert,update,references\t商品名称
category\tvarchar(30)\tutf8mb4_0900_ai_ci\tNO\t\tNULL\t\tselect,insert,update,references\t商品类别
price\tdecimal(10,2)\tNULL\tNO\t\tNULL\t\tselect,insert,update,references\t当前售价，元
stock\tint unsigned\tNULL\tNO\t\tNULL\t\tselect,insert,update,references\t库存数量
enabled\ttinyint unsigned\tNULL\tNO\t\t1\t\tselect,insert,update,references\t启用状态：0 下架，1 上架
Field\tType\tCollation\tNull\tKey\tDefault\tExtra\tPrivileges\tComment
id\tbigint unsigned\tNULL\tNO\tPRI\tNULL\tauto_increment\tselect,insert,update,references\t订单 ID
order_no\tvarchar(32)\tutf8mb4_0900_ai_ci\tNO\tUNI\tNULL\t\tselect,insert,update,references\t订单号
customer_id\tbigint unsigned\tNULL\tNO\tMUL\tNULL\t\tselect,insert,update,references\t客户 ID
status\tvarchar(16)\tutf8mb4_0900_ai_ci\tNO\t\tNULL\t\tselect,insert,update,references\t状态：pending 待支付，paid 已支付，cancelled 已取消，refunded 已退款
total_amount\tdecimal(12,2)\tNULL\tNO\t\tNULL\t\tselect,insert,update,references\t下单金额，等于明细金额总和
remark\tvarchar(200)\tutf8mb4_0900_ai_ci\tYES\t\tNULL\t\tselect,insert,update,references\t备注，NULL 与空字符串分别保留
created_at\tdatetime(6)\tNULL\tNO\t\tNULL\t\tselect,insert,update,references\t下单时间，实验约定北京时间
paid_at\tdatetime(6)\tNULL\tYES\t\tNULL\t\tselect,insert,update,references\t支付时间，未支付为 NULL
```

## Q13 查看手机号长度、城市字符数与字节数，用COALESCE展示NULL。

COALESCE不替换空串；字符不等于字节；手机号不参与算术。

```text
id\tphone\tphone_chars\tcity\tcity_chars\tcity_bytes\tdisplay_city
1\t13800000001\t11\t北京\t2\t6\t北京
2\t13800000002\t11\t上海\t2\t6\t上海
3\t13800000003\t11\t北京\t2\t6\t北京
4\t13800000004\t11\tNULL\tNULL\tNULL\t未知
5\t13800000005\t11\t广州\t2\t6\t广州
6\t13800000006\t11\t深圳\t2\t6\t深圳
7\t13800000007\t11\t\t0\t0\t
8\t13800000008\t11\t杭州\t2\t6\t杭州
```

## Q14 对比DECIMAL加法与近似浮点比较。

0.30、1、0；格式化显示不代表内部精度。

```text
decimal_sum\tdecimal_equal\tdouble_equal
0.30\t1\t0
```

## Q15 查看微秒与会话时区；认识DATETIME与TIMESTAMP差异。

订单10微秒500000；DATETIME本身不自动保存或转换时区；本章约定北京时间字面量。

```text
id\tcreated_at\torder_date\tmicros
9\t2026-11-24 00:00:00.000000\t2026-11-24\t0
10\t2026-11-24 23:59:59.500000\t2026-11-24\t500000
11\t2026-11-25 00:00:00.000000\t2026-11-25\t0
session_time_zone\tsystem_time_zone
SYSTEM\tUTC
```

## Q16 新增测试客户，获取自增ID，核对后回滚。

回滚后消失，自增ID可能出现空洞。

```text
id\tname\tphone
9\t练习客户\t13999990001
```

## Q17 一次新增两位客户，城市分别NULL和空串，回滚。

2行；INSERT指定列名。

```text
name\tphone\tcity
练习甲\t13999990002\tNULL
练习乙\t13999990003
```

## Q18 修改客户4城市为杭州，先查后改、核对并回滚。

1行；ROW_COUNT紧接DML，驱动可能配置匹配/实际改动的不同口径。

```text
id\tname\tcity
4\t赵六\tNULL
changed_rows
1
id\tname\tcity
4\t赵六\t杭州
```

## Q19 有库存的上架数码商品涨价10%，保留两位小数，回滚。

商品1=328.90、2=108.90；历史订单单价不变。

```text
id\tprice
1\t299.00
2\t99.00
id\tprice
1\t328.90
2\t108.90
```

## Q20 将未知或空串城市统一改为待补充，回滚。

客户4、7；其他城市不变。

```text
id\tcity
4\t待补充
7\t待补充
```

## Q21 购买商品1三件，库存足够才原子扣减，回滚。

影响1行，库存17；并发原理第五章深入。

```text
changed_rows
1
id\tstock
1\t17
```

## Q22 尝试购买无库存的商品4一件，检查行数，回滚。

影响0行、库存0。

```text
changed_rows
0
id\tstock
4\t0
```

## Q23 CASE按ID批量设置不同商品价格，回滚。

1=289、2=89；CASE不代表可以省WHERE。

```text
id\tprice
1\t289.00
2\t89.00
```

## Q24 新增无订单测试客户后删除，核对并回滚。

删1、剩0；直接删除被订单引用客户会受外键阻止，错误另行演示。

```text
id\tname
12\t待删除
deleted_rows
1
remaining
0
```

## Q25 订单3仅在pending时可取消，重复操作并观察影响行数，回滚。

第一次1、第二次0。

```text
first_change
1
second_change
0
```

## Q26 统计总订单、非NULL备注、不同下单客户数。

12、7、6；COUNT(col)数空串但不数NULL；7个非NULL备注包含3个空串。

```text
order_count\tnonnull_remarks\tcustomer_count
12\t7\t6
```

## Q27 按状态统计订单数和金额。

paid 7/1360.10；pending 2/277；cancelled 2/130；refunded 1/299。

```text
status\torder_count\tamount
cancelled\t2\t130.00
paid\t7\t1360.10
pending\t2\t277.00
refunded\t1\t299.00
```

## Q28 按客户汇总当前paid订单金额和笔数。

客户1=756.90、2=218.80、3=178、6=115.50、4=90.90。

```text
customer_id\tpaid_count\tpaid_amount
1\t2\t756.90
2\t2\t218.80
3\t1\t178.00
6\t1\t115.50
4\t1\t90.90
```

## Q29 找paid总金额超过200元的客户。

客户1、2；WHERE过滤行，HAVING过滤组。

```text
customer_id\tpaid_amount
1\t756.90
2\t218.80
```

## Q30 按下单日期统计当前paid订单数和金额。

11-20=517.80、22=90.90、23=178、24=358.90、25=214.50；无订单日不自动补0。

```text
day\tpaid_count\tamount
2026-11-20\t2\t517.80
2026-11-22\t1\t90.90
2026-11-23\t1\t178.00
2026-11-24\t1\t358.90
2026-11-25\t2\t214.50
```

## Q31 一条SQL统计总数、paid数、pending数、paid金额和paid比例。

12、7、2、1360.10、58.33；NULLIF防除0。

```text
total_count\tpaid_count\tpending_count\tpaid_amount\tpaid_percent
12\t7\t2\t1360.10\t58.33
```

## Q32 统计paid订单总额、均值、最小、最大值。

1360.10、194.30、90.90、398。

```text
total\taverage\tminimum\tmaximum
1360.10\t194.30\t90.90\t398.00
```

## Q33 无匹配数据时观察COUNT、SUM和COALESCE。

0、NULL、0；无GROUP BY聚合返回1行，分组无匹配返回0行。

```text
count_rows\traw_sum\tdisplay_sum
0\tNULL\t0.00
```

## Q34 订单列表带客户姓名、城市、状态、金额。

12行；理解别名和ON。

```text
id\torder_no\tcustomer_name\tcity\tstatus\ttotal_amount
1\tO20261120001\t张三\t北京\tpaid\t398.00
2\tO20261120002\t李四\t上海\tpaid\t119.80
3\tO20261121001\t张三\t北京\tpending\t79.00
4\tO20261121002\t王五\t北京\tcancelled\t99.00
5\tO20261122001\t赵六\tNULL\tpaid\t90.90
6\tO20261122002\t李四\t上海\trefunded\t299.00
7\tO20261123001\t王五\t北京\tpaid\t178.00
8\tO20261123002\t钱七\t广州\tcancelled\t31.00
9\tO20261124001\t张三\t北京\tpaid\t358.90
10\tO20261124002\t赵六\tNULL\tpending\t198.00
11\tO20261125001\t孙八\t深圳\tpaid\t115.50
12\tO20261125002\t李四\t上海\tpaid\t99.00
```

## Q35 查订单1的客户、商品、数量、历史单价和小计。

2行，299、99；历史金额不能用商品现价。

```text
order_no\tcustomer_name\tproduct_name\tquantity\tunit_price\tline_amount
O20261120001\t张三\t机械键盘\t1\t299.00\t299.00
O20261120001\t张三\t无线鼠标\t1\t99.00\t99.00
```

## Q36 列出所有客户及订单数量，包括0单客户。

8行，7、8为0；COUNT(*)会把LEFT JOIN保留行数成1。

```text
id\tname\torder_count
1\t张三\t3
2\t李四\t3
3\t王五\t2
4\t赵六\t2
5\t钱七\t1
6\t孙八\t1
7\t周九\t0
8\t吴十\t0
```

## Q37 查从未下单客户，用LEFT JOIN。

7、8；用不可空主键判断未匹配。

```text
id\tname
7\t周九
8\t吴十
```

## Q38 保留全部客户，仅统计当前paid笔数与金额。

8行，5、7、8为0；paid条件放ON，比较放WHERE后的差异。

```text
id\tname\tpaid_count\tpaid_amount
1\t张三\t2\t756.90
2\t李四\t2\t218.80
3\t王五\t1\t178.00
4\t赵六\t1\t90.90
5\t钱七\t0\t0.00
6\t孙八\t1\t115.50
7\t周九\t0\t0.00
8\t吴十\t0\t0.00
```

## Q39 按商品统计paid订单销量和历史成交额。

商品1=598、2=396、3=239.60、4=79、5=47.50。

```text
id\tname\tunits\tamount
1\t机械键盘\t2\t598.00
2\t无线鼠标\t4\t396.00
3\tSQL 入门书\t4\t239.60
4\t保温杯\t1\t79.00
5\t笔记本\t3\t47.50
```

## Q40 保留全部商品，包括未售出商品，统计paid销量。

6行，商品6销量0；先聚合再关联。

```text
id\tname\tpaid_units
1\t机械键盘\t2
2\t无线鼠标\t4
3\tSQL 入门书\t4
4\t保温杯\t1
5\t笔记本\t3
6\t旧款耳机\t0
```

## Q41 订单2关联明细及支付尝试，观察行放大与错误汇总。

1明细×2支付=2行，错误金额239.60；SUM(DISTINCT金额)不是通用修复。

```text
id\titem_id\tpayment_id\tstatus
2\t3\t2\tfailed
2\t3\t3\tsuccess
id\twrong_amount
2\t239.60
```

## Q42 每订单一行，显示明细总额、支付次数及成功支付流水金额。

12行，订单2尝试2次、成功119.80；历史成功支付不等于扣退款后的净收入。

```text
id\ttotal_amount\titem_amount\tattempts\tsuccess_amount
1\t398.00\t398.00\t1\t398.00
2\t119.80\t119.80\t2\t119.80
3\t79.00\t79.00\t0\t0.00
4\t99.00\t99.00\t0\t0.00
5\t90.90\t90.90\t1\t90.90
6\t299.00\t299.00\t1\t299.00
7\t178.00\t178.00\t1\t178.00
8\t31.00\t31.00\t0\t0.00
9\t358.90\t358.90\t2\t358.90
10\t198.00\t198.00\t1\t0.00
11\t115.50\t115.50\t1\t115.50
12\t99.00\t99.00\t1\t99.00
```

## Q43 用NOT EXISTS查从未下单客户。

7、8，与LEFT JOIN对照。

```text
id\tname
7\t周九
8\t吴十
```

## Q44 查买过SQL入门书且订单当前paid的客户，每人一行。

1、2、4；EXISTS不放大外层客户行。

```text
id\tname
1\t张三
2\t李四
4\t赵六
```

## Q45 查高于paid订单平均金额的paid订单。

订单1、9。

```text
id\ttotal_amount
1\t398.00
9\t358.90
```

## Q46 查下过单但从无当前paid订单的客户。

客户5；不是从未下单。

```text
id\tname
5\t钱七
```

## Q47 查支付失败过但从未成功支付的订单。

订单10；订单2、9后来成功了。

```text
id\tstatus
10\tpending
```

## Q48 用ROW_NUMBER查每位有订单客户的最新一单，时间相同按ID大者。

客户1→9、2→12、3→7、4→10、5→8、6→11。

```text
id\tcustomer_id\tcreated_at
9\t1\t2026-11-24 00:00:00.000000
12\t2\t2026-11-25 18:00:00.000000
7\t3\t2026-11-23 08:00:00.000000
10\t4\t2026-11-24 23:59:59.500000
8\t5\t2026-11-23 08:00:00.000000
11\t6\t2026-11-25 00:00:00.000000
```

## Q49 每个类别取paid成交额最高1件商品，同额按商品ID小者。

数码机械键盘、图书SQL入门书、日用保温杯、文具笔记本；无销售类别不出现。

```text
id\tname\tcategory\tamount
3\tSQL 入门书\t图书\t239.60
1\t机械键盘\t数码\t598.00
5\t笔记本\t文具\t47.50
4\t保温杯\t日用\t79.00
```

## Q50 按下单日汇总paid金额并计算累计金额。

累计最终1360.10，无订单日不自动补0。

```text
day\tamount\trunning_amount
2026-11-20\t517.80\t517.80
2026-11-22\t90.90\t608.70
2026-11-23\t178.00\t786.70
2026-11-24\t358.90\t1145.60
2026-11-25\t214.50\t1360.10
```

## Q51 按paid总金额查询客户前3名并显示姓名。

张三756.90、李四218.80、王五178。

```text
id\tname\tamount
1\t张三\t756.90
2\t李四\t218.80
3\t王五\t178.00
```

## Q52 找订单头金额与明细金额不一致的订单。

初始0行；可事务内改订单头金额制造异常再回滚。

```text
（0 行）
```

## Q53 UNION ALL合并从未下单、下过单但无paid两类客户，标记原因。

5、7、8；本题两组互斥，UNION去重而UNION ALL保留重复。

```text
id\tname\treason
5\t钱七\t下单但无paid
7\t周九\t从未下单
8\t吴十\t从未下单
```

## 校验结论

53 题全部成功执行；关键金额、计数、日期边界、无订单客户、失败未成功支付订单和金额一致性检查通过。
验证前后五张表内容一致；自增计数器可能前进。
