# 第二章：手写原生 SQL

## 当前环境

- MySQL 8.4.13，Docker 容器 `docker-guestbook-mysql-1`，地址 `127.0.0.1:3306`。
- 数据库沿用 **mysql_lab**，新增 `shop_*` 五表；原 `users`/`messages` 保留供百万行索引实验。
- 初始化已执行；统一入口为 [../init.sql](../init.sql)，当前库无需再次初始化。需要恢复时，只针对本章五张表准备恢复操作。
- 业务库 `guestbook` 未修改。本章不要求手写 DDL，但要读懂字段、约束、索引及 DDL 隐式提交。

## 表关系与数据规模

```mermaid
erDiagram
    shop_customers ||--o{ shop_orders : 下单
    shop_orders ||--|{ shop_order_items : 包含
    shop_products ||--o{ shop_order_items : 被购买
    shop_orders ||--o{ shop_payments : 支付尝试
```

| 表 | 行数 | 重点字段 |
|---|---:|---|
| shop_customers | 8 | id/name/phone/city/enabled/created_at |
| shop_products | 6 | id/name/category/price/stock/enabled |
| shop_orders | 12 | id/order_no/customer_id/status/total_amount/remark/created_at/paid_at |
| shop_order_items | 17 | id/order_id/product_id/quantity/unit_price |
| shop_payments | 11 | id/order_id/status/amount/created_at |

字段精确类型与含义见 [init.sql](../init.sql) 或 `SHOW FULL COLUMNS`。状态值为本实验契约：订单 pending/paid/cancelled/refunded；支付 success/failed；enabled 0/1。金额单位元，paid统计只含当前已支付未退款订单；成功支付流水不能直接当扣退款后的净收入。DATETIME字面量约定北京时间。

数据特意包含：无订单客户、无销量商品、库存为0、禁用客户、NULL与空串、失败后成功的支付、同一时间多单、微秒日期边界、历史单价与当前售价不同。可人工核对，先学正确性，后续再扩量研究性能。

## 分节安排

| 小节 | 内容 | 练习 |
|---|---|---|
| 2.1 | 连接、认识表、SELECT字段/别名、WHERE、AND/OR/IN、LIKE、NULL、日期、ORDER BY/LIMIT | Q01—Q11 |
| 2.2 | MySQL数据类型、精度、字符/字节、空值、日期时间和时区；约束与DDL简读 | Q12—Q15 + 课堂约束/时区演示 |
| 2.3 | INSERT、批量新增、LAST_INSERT_ID、UPDATE、CASE、条件扣库存、状态流转、DELETE、事务检查与回滚 | Q16—Q25 |
| 2.4 | COUNT/SUM/AVG/MIN/MAX、GROUP BY/HAVING、条件统计、占比、按日汇总、空结果 | Q26—Q33 |
| 2.5 | INNER/LEFT JOIN、四表明细、零值保留、无关联数据、一对多放大、先聚合再关联 | Q34—Q42 |
| 2.6 | EXISTS/NOT EXISTS、标量/派生子查询、CTE、ROW_NUMBER、分组TopN、累计、UNION ALL、对账 | Q43—Q53 |
| 2.7 | 综合业务需求手写与回顾：订单筛选、客户统计、库存更新、销量排行、支付对账 | 从题库组合变式，附答案分析 |

每个小节可拆为多次学习。按概念→语法模板→逐行例子→手写→结果核对→小结推进。题目与答案分开，参考题附推理；允许先写再看答案，也可直接读答案提出问题。不能把教师验证记为学习者完成。

## 文件怎么用

| 文件 | 用途 |
|---|---|
| [SQL练习题.md](../../backend/SQL练习题.md) | backend 目录中的 30 道分类实操题，包含题目、要求和期望结果；在 PyCharm 控制台作答 |
| workbook.sql | PyCharm绑定mysql_lab会话，在题号下手写，执行选区 |
| exercises.md | 53道业务题与统一口径 |
| answers.sql | 分题参考SQL、事务与核对要点，不要求一次运行全篇 |
| verified-results.md | 教师逐题在实际MySQL执行得到的结果，方便核对 |
| data-types.md | 数据类型与选型复习笔记 |
| ../init.sql | 统一的建库、建表与种子数据入口，当前库已经执行 |
| verify.py | 教师验证答案与基线，不用于学习者进度打勾 |
| learning-notes.md | 本轮手写练习进度、易错点和已确认的写法 |

## 数据类型教学范围

见 `data-types.md`。不只认名称，还要理解范围、精度、NULL、字符数与字节、时区、约束失败。JSON、排序规则、时间戳转换等按课堂增加小型对照实验；不修改全局SQL模式来掩盖错误。

## 验证与进度

53道参考答案的实际验证结果见 [verified-results.md](verified-results.md)。当前正在做组合筛选、分组、多表查询与子查询练习；已经练过的内容见 [learning-notes.md](learning-notes.md)。数据类型、增删改、窗口函数等尚未系统学习，本章未完成。教师验证通过不等于学习者完成。

验证工具直接读取 `answers.sql` 的 Q01—Q53，避免维护第二份 SQL。默认在 `mysql_lab` 执行，可用 `--database 库名` 指定新初始化的测试库。写操作均回滚，但自增计数器可能前进，因此不要在正在进行其他实验的会话期间运行。示例：

```bash
python3 mysql-lab/chapter-02/verify.py --database mysql_lab --output /tmp/mysql-lab-results.md
```

后续数据扩量按场景准备固定种子的脚本，分别覆盖均匀/倾斜分布、热点、低/高选择性；记录行数、分布、生成方式和恢复办法。
