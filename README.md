# cn-workday

中国法定节假日与调休工作日计算库（MoonBit）

纯 MoonBit 实现的中国法定节假日与调休工作日引擎。内置 2026/2027 年国务院办公厅公布的放假调休安排（逐条标注来源），回答“某天上不上班、往后 N 个工作日是哪天、区间内有几个工作日”。

## 计划 API

- `is_workday(date)` / `is_holiday(date)` / `holiday_name(date)`
- `next_workday(date)`
- `add_workdays(date, n)`（n 可正可负）
- `count_workdays(start, end)`

支持以 JSON 注入自定义覆盖日历（公司年假、地方安排），覆盖优先级明确；未覆盖年份明确报错，不静默按周末猜测。

## CLI（计划）

```text
cn-workday check 2027-02-14
cn-workday add 2026-12-31 5
cn-workday count 2027-01-01 2027-01-31
```

输出支持文本与 JSON。

## 适用场景

考勤排班、合同期限、物流时效、定时任务避开节假日与调休。

## 验收交付

公开仓库、README、CLI 示例、覆盖官方通知全部条目的黄金测试与性质测试。AI 辅助开发。
