"""逐题验证 answers.sql；写操作回滚，但自增计数器可能前进。"""

import argparse
import subprocess
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parent
NEWLINE = chr(10)
TAB = chr(9)
TABLES = (
    "shop_customers",
    "shop_products",
    "shop_orders",
    "shop_order_items",
    "shop_payments",
)


# 执行 SQL 并在数据库错误时立即停止
def execute(sql: str, database: str, container: str) -> str:
    command = [
        "docker",
        "exec",
        "-i",
        container,
        "sh",
        "-c",
        (
            'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot '
            '--default-character-set=utf8mb4 --batch --database="$1"'
        ),
        "mysql-lab-verify",
        database,
    ]
    result = subprocess.run(
        command, input=sql, text=True, capture_output=True, check=False
    )
    if result.returncode:
        raise RuntimeError(result.stderr.strip())
    return result.stdout.strip()


# 记录五张表内容以检查写入练习是否完整回滚
def snapshot(database: str, container: str) -> str:
    return execute(
        NEWLINE.join(f"SELECT * FROM {name} ORDER BY id;" for name in TABLES),
        database,
        container,
    )


# 从参考答案读取题目和 SQL，避免维护重复题库
def read_exercises() -> list[tuple[int, str, str, str]]:
    source = (ROOT / "answers.sql").read_text(encoding="utf-8")
    lines = source.splitlines()
    starts = [i for i, line in enumerate(lines) if line.startswith("-- Q")]
    exercises = []
    for index, start in enumerate(starts):
        heading = lines[start]
        number = int(heading[4:6])
        question = heading.split("] ", 1)[1]
        if not lines[start + 1].startswith("-- 核对："):
            raise ValueError(f"Q{number:02d} 缺少核对注释")
        note = lines[start + 1].removeprefix("-- 核对：")
        end = starts[index + 1] if index + 1 < len(starts) else len(lines)
        sql = NEWLINE.join(lines[start + 2 : end]).strip()
        if not sql:
            raise ValueError(f"Q{number:02d} 缺少 SQL")
        exercises.append((number, question, note, sql))
    if [item[0] for item in exercises] != list(range(1, 54)):
        raise ValueError("answers.sql 必须按顺序包含 Q01—Q53")
    return exercises


# 核对关键金额、计数、日期边界及关联结果
def check_results(results: dict[int, str]) -> None:
    expected_last_rows = {
        14: ["0.30", "1", "0"],
        26: ["12", "7", "6"],
        31: ["12", "7", "2", "1360.10", "58.33"],
        33: ["0", "NULL", "0.00"],
    }
    for number, expected in expected_last_rows.items():
        if results[number].splitlines()[-1].split(TAB) != expected:
            raise ValueError(f"Q{number:02d} 结果不符合种子数据预期：{results[number]}")
    for number, expected_ids in {8: ["9", "10"], 37: ["7", "8"], 47: ["10"]}.items():
        actual_ids = [row.split(TAB)[0] for row in results[number].splitlines()[1:]]
        if actual_ids != expected_ids:
            raise ValueError(f"Q{number:02d} ID 不符合预期：{actual_ids}")
    if results[52]:
        raise ValueError(f"Q52 订单金额与明细不一致：{results[52]}")


# 执行参考答案并生成带实际环境信息的报告
def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--database", default="mysql_lab")
    parser.add_argument("--container", default="docker-guestbook-mysql-1")
    parser.add_argument("--output", type=Path, default=ROOT / "verified-results.md")
    args = parser.parse_args()
    exercises = read_exercises()
    before = snapshot(args.database, args.container)
    version = execute("SELECT VERSION();", args.database, args.container).splitlines()[
        -1
    ]
    timestamp = datetime.now(ZoneInfo("Asia/Shanghai")).strftime("%Y-%m-%d %H:%M:%S")
    report = [
        "# 第二章参考答案实测结果",
        "",
        f"执行时间：{timestamp}（Asia/Shanghai）。MySQL {version}。",
        f"验证数据库：`{args.database}`。题目数据来自 init.sql。",
        "以下为教师验证，不代表学习者已完成；Q16—Q25 写操作检查后回滚。",
        "自增序号不保证连续，重复验证时新增客户的 ID 可能变化。",
        "下方列分隔符显示为反斜杠加 t，以保留空字符串列。",
        "",
    ]
    results: dict[int, str] = {}
    try:
        for number, question, note, sql in exercises:
            output = execute(
                "SET NAMES utf8mb4;" + NEWLINE + sql, args.database, args.container
            )
            results[number] = output
            report.extend(
                [
                    f"## Q{number:02d} {question}",
                    "",
                    note,
                    "",
                    "```text",
                    output.replace(TAB, chr(92) + "t") or "（0 行）",
                    "```",
                    "",
                ]
            )
    finally:
        if snapshot(args.database, args.container) != before:
            raise RuntimeError("验证前后五表内容不一致，请检查练习事务")
    check_results(results)
    report.extend(
        [
            "## 校验结论",
            "",
            (
                f"{len(exercises)} 题全部成功执行；关键金额、计数、日期边界、无订单客户、"
                "失败未成功支付订单和金额一致性检查通过。"
            ),
            "验证前后五张表内容一致；自增计数器可能前进。",
            "",
        ]
    )
    args.output.write_text(NEWLINE.join(report), encoding="utf-8")
    print(
        f"{len(exercises)} exercises executed; result and data snapshot checks passed."
    )


if __name__ == "__main__":
    main()
