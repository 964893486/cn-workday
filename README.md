# cn-workday

中国法定节假日与调休工作日计算库（MoonBit）

纯 MoonBit 实现的中国法定节假日与调休工作日引擎。内置 2026/2027 年国务院办公厅公布的放假调休安排（逐条标注来源），回答“某天上不上班、往后 N 个工作日是哪天、区间内有几个工作日”。

数据来源：

- 2026 年：《国务院办公厅关于2026年部分节假日安排的通知》国办发明电〔2025〕7号
- 2027 年：《国务院办公厅关于2027年部分节假日安排的通知》国办发明电〔2026〕10号

## API

is_workday(date) / is_holiday(date) / holiday_name(date) / next_workday(date) / add_workdays(date, n)（n 可正可负）/ count_workdays(start, end)（闭区间）/ is_workday_with(date, overrides)（自定义覆盖优先）/ parse_date("2027-02-14")。均返回 Result，未覆盖年份（非 2026/2027）明确报错。

判定优先级：自定义覆盖 > 调休上班日 > 法定放假区间 > 周末。

## CLI

moon run cmd/main -- check 2027-02-14  → 2027-02-14 上班
moon run cmd/main -- check 2027-02-13  → 2027-02-13 休息（春节）
moon run cmd/main -- add 2026-12-31 5  → 2027-01-08
moon run cmd/main -- count 2027-01-01 2027-01-31  → 21

## 测试

moon test。黄金测试逐条覆盖两份官方通知的全部放假区间与调休上班日；性质测试覆盖 add_workdays 往返、count 与逐日枚举一致、日期换算往返。

## 适用场景

考勤排班、合同期限、物流时效、定时任务避开节假日与调休。

AI 辅助开发。MIT 许可证。
