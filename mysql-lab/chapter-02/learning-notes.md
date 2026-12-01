# 第二章手写练习记录

本记录整理课堂对话中的已练内容，作为复习索引；不代表第二章全部学完。题库 Q01—Q53 与课堂组合练习编号分别计数。

## 当前进度

| 课堂组合练习 | 内容 | 状态 |
|---|---|---|
| 1 | paid/pending 订单组合筛选、金额、日期范围、稳定排序 | 已练；注意结束日期边界 |
| 2 | 订单关联客户，展示订单明细 | 已练；明细查询无需 GROUP BY |
| 3 | 按客户汇总 paid 金额与笔数，用 HAVING 筛选 | 已练；另练 paid/pending 至少两单且总额超过 250 |
| 4 | 保留全部客户，统计 paid 订单，包含零单客户 | 已讲解并核对 ON / WHERE 的差异 |
| 5 | 商品 paid 销量及成交额排行，派生表先聚合 | 已练；补充讲解 GROUP BY 与按日、按客户汇总 |
| 6 | 支付失败过，但从未成功支付的订单 | 当前下一题，对应题库 Q47 的变式 |
| 7 | 明细与支付同时关联导致行数放大，先聚合再关联 | 待练，对应题库 Q41—Q42 的变式 |

尚需系统学习：数据类型、增删改、MySQL 常用函数、更多子查询、CTE、窗口函数及综合练习。

## 复习要点

### 1. 日期范围用左闭右开

查询 2026-11-20 至 2026-11-24 的整天数据：

```sql
WHERE so.created_at >= '2026-11-20 00:00:00'
  AND so.created_at < '2026-11-25 00:00:00'
```

`BETWEEN '2026-11-20' AND '2026-11-24'` 的结束值相当于 24 日零点，会遗漏当天后续数据。订单 10 在 `23:59:59.500000`，即使用结束时间 `23:59:59` 也会漏掉。

### 2. GROUP BY 决定一行代表什么

- 不分组的订单明细：一行代表一个订单。
- `GROUP BY customer_id`：一行代表一位客户的订单汇总。
- `GROUP BY DATE(created_at), customer_id`：一行代表某天、某位客户的汇总。

分组后，SELECT 中的表达式应为分组键、聚合值，或由分组键能唯一确定的字段。例如同一客户有多张订单，按客户分组后直接选订单 ID，就没有唯一答案，会触发 ONLY_FULL_GROUP_BY。保持该模式开启。MySQL 可识别部分函数依赖，例如按客户表主键分组后选择客户姓名。

`ORDER BY` 与 `GROUP BY` 可以一起用；排序可以按分组键，也可以按聚合结果，不要求只按汇总金额排序。WHERE 在分组前过滤行，HAVING 在分组后过滤组。

### 3. LEFT JOIN 保留左表，WHERE 仍会过滤结果

从客户出发统计全部客户的 paid 订单，应把 paid 条件放到订单关联条件里：

```sql
SELECT sc.id, sc.name, COUNT(so.id) AS paid_count,
       COALESCE(SUM(so.total_amount), 0) AS paid_amount
FROM shop_customers AS sc
LEFT JOIN shop_orders AS so
  ON so.customer_id = sc.id AND so.status = 'paid'
GROUP BY sc.id
ORDER BY sc.id;
```

`WHERE so.status = 'paid' OR so.status IS NULL` 无法保留只有 cancelled 订单的钱七：关联时已经匹配到订单，不会再额外生成一行 NULL，之后 WHERE 把那行过滤掉。

`COUNT(so.id)` 不数补出的 NULL；`COUNT(*)` 会数那一行。SUM 没有可加的值时返回 NULL，需要时用 COALESCE 展示 0。

如果左表是订单，`LEFT JOIN 客户 ON ... AND so.status='paid'` 只控制是否匹配客户，仍然保留非 paid 订单。只统计 paid 订单时，把订单状态条件放在 WHERE。

### 4. 日期展示和分组粒度要一致

已修正通过的按天、按客户汇总：

```sql
SELECT DATE(so.created_at) AS order_date, sc.id, sc.name,
       COUNT(so.id) AS paid_count, SUM(so.total_amount) AS paid_amount
FROM shop_orders AS so
LEFT JOIN shop_customers AS sc ON sc.id = so.customer_id
WHERE so.status = 'paid'
GROUP BY DATE(so.created_at), sc.id
ORDER BY DATE(so.created_at), sc.id;
```

只在 SELECT 中使用 DATE，并不会改变 `GROUP BY so.created_at` 按完整时间分组的行为。当前种子数据每个“日期 + 客户”只有一张 paid 订单，因此结果不足以体现多单合并；后续需补充同日同客户多单的对照实验。

## 当前题：失败过且从未成功的订单

使用 `shop_orders` 和 `shop_payments`：至少有一条 failed 支付记录，并且没有任何 success 支付记录。输出订单 ID、订单号、订单状态，按订单 ID 升序，每订单一行。期望只有订单 10；订单 2、9 失败后成功，应排除。
