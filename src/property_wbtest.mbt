///|
/// 性质测试：add_workdays 往返、count 与逐日枚举一致、
/// 日期天数换算往返、next_workday 结果必为工作日。

///|
test "add_workdays 正负往返一致" {
  for month in 1..<=12 {
    let start : Date = { year: 2026, month, day: 1, }
    if is_workday(start) == Ok(true) {
      for n in [1, 5, 20, 60] {
        let forward = add_workdays(start, n).unwrap()
        assert_eq(add_workdays(forward, -n), Ok(start))
      }
    }
  }
}

///|
test "count_workdays 与逐日枚举一致" {
  let start : Date = { year: 2026, month: 9, day: 1, }
  let end : Date = { year: 2026, month: 11, day: 30, }
  let mut enumerated = 0
  let mut cur = start
  while cur.to_days() <= end.to_days() {
    if is_workday(cur) == Ok(true) {
      enumerated += 1
    }
    cur = cur.add_days(1)
  }
  assert_eq(count_workdays(start, end), Ok(enumerated))
  let mid : Date = { year: 2026, month: 10, day: 15, }
  let left = count_workdays(start, mid).unwrap()
  let right = count_workdays(mid.add_days(1), end).unwrap()
  assert_eq(left + right, enumerated)
}

///|
test "日期与天数换算往返" {
  let mut cur : Date = { year: 2026, month: 1, day: 1, }
  for _ in 0..<730 {
    assert_eq(date_from_days(cur.to_days()), cur)
    assert_eq(cur.add_days(1).weekday(), (cur.weekday() + 1) % 7)
    cur = cur.add_days(1)
  }
}

///|
test "next_workday 结果必为工作日且间隔最小" {
  let mut cur : Date = { year: 2027, month: 1, day: 1, }
  for _ in 0..<300 {
    let next = next_workday(cur).unwrap()
    assert_eq(is_workday(next), Ok(true))
    assert_true(next.to_days() > cur.to_days())
    let mut between = cur.add_days(1)
    while between.to_days() < next.to_days() {
      assert_eq(is_workday(between), Ok(false))
      between = between.add_days(1)
    }
    cur = cur.add_days(1)
  }
}
