///|
/// 黄金测试：逐条覆盖两份国务院办公厅通知的放假区间与调休上班日。
/// 2026：国办发明电〔2025〕7号；2027：国办发明电〔2026〕10号。

///|
fn d(year : Int32, month : Int32, day : Int32) -> Date {
  { year, month, day, }
}

///|
test "2026 放假区间均为休息日" {
  for range in holiday_ranges {
    if range.start_code / 10000 == 2026 {
      let start = date_from_code(range.start_code)
      let end = date_from_code(range.end_code)
      let mut cur = start
      while cur.to_days() <= end.to_days() {
        assert_eq(is_workday(cur), Ok(false))
        assert_eq(holiday_name(cur), Ok(Some(range.name)))
        cur = cur.add_days(1)
      }
    }
  }
}

///|
test "2027 放假区间均为休息日" {
  for range in holiday_ranges {
    if range.start_code / 10000 == 2027 {
      let start = date_from_code(range.start_code)
      let end = date_from_code(range.end_code)
      let mut cur = start
      while cur.to_days() <= end.to_days() {
        assert_eq(is_workday(cur), Ok(false))
        assert_eq(holiday_name(cur), Ok(Some(range.name)))
        cur = cur.add_days(1)
      }
    }
  }
}

///|
fn date_from_code(code : Int32) -> Date {
  { year: code / 10000, month: code / 100 % 100, day: code % 100, }
}

///|
test "全部调休上班日均为工作日" {
  assert_eq(adjusted_workdays.length(), 11)
  for code in adjusted_workdays {
    assert_eq(is_workday(date_from_code(code)), Ok(true))
  }
}

///|
test "普通周末休息、普通工作日上班" {
  assert_eq(is_workday(d(2026, 3, 7)), Ok(false))
  assert_eq(is_workday(d(2026, 3, 8)), Ok(false))
  assert_eq(is_workday(d(2026, 3, 9)), Ok(true))
  assert_eq(is_workday(d(2027, 6, 10)), Ok(true))
  assert_eq(is_workday(d(2027, 9, 16)), Ok(true))
}

///|
test "未覆盖年份明确报错" {
  assert_true(is_workday(d(2025, 12, 31)) is Err(_))
  assert_true(is_workday(d(2028, 1, 3)) is Err(_))
  assert_true(add_workdays(d(2027, 12, 31), 1) is Err(_))
}

///|
test "add_workdays 黄金值" {
  assert_eq(add_workdays(d(2026, 2, 14), 1), Ok(d(2026, 2, 24)))
  assert_eq(add_workdays(d(2026, 2, 24), -1), Ok(d(2026, 2, 14)))
  assert_eq(add_workdays(d(2026, 12, 31), 5), Ok(d(2027, 1, 8)))
  assert_eq(add_workdays(d(2027, 1, 8), -5), Ok(d(2026, 12, 31)))
  assert_eq(add_workdays(d(2027, 2, 14), 0), Ok(d(2027, 2, 14)))
  assert_eq(next_workday(d(2027, 2, 13)), Ok(d(2027, 2, 14)))
}

///|
test "count_workdays 黄金值" {
  assert_eq(count_workdays(d(2026, 1, 1), d(2026, 12, 31)), Ok(248))
  assert_eq(count_workdays(d(2027, 1, 1), d(2027, 12, 31)), Ok(248))
  assert_eq(count_workdays(d(2027, 1, 1), d(2027, 1, 31)), Ok(21))
  assert_eq(count_workdays(d(2026, 2, 1), d(2026, 2, 28)), Ok(16))
  assert_true(count_workdays(d(2027, 1, 31), d(2027, 1, 1)) is Err(_))
}

///|
test "自定义覆盖优先于法定日历" {
  let overrides : Array[Override] = [
    { date: d(2026, 3, 9), workday: false, },
    { date: d(2026, 3, 7), workday: true, },
  ]
  assert_eq(is_workday_with(d(2026, 3, 9), overrides), Ok(false))
  assert_eq(is_workday_with(d(2026, 3, 7), overrides), Ok(true))
  assert_eq(is_workday_with(d(2026, 3, 10), overrides), Ok(true))
}

///|
test "日期解析与星期" {
  assert_eq(parse_date("2027-02-14"), Ok(d(2027, 2, 14)))
  assert_eq(d(2027, 2, 14).weekday(), 0)
  assert_eq(d(2026, 1, 1).weekday(), 4)
  assert_true(parse_date("2027-2-14") is Err(_))
  assert_true(parse_date("2027-02-30") is Err(_))
  assert_true(parse_date("hello") is Err(_))
}
