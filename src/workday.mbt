///|
/// 工作日计算 API。
///
/// 判定优先级：自定义覆盖 > 调休上班日 > 法定放假区间 > 周末。
/// 未覆盖年份（非 2026 / 2027）返回 Err，不静默按周末猜测。

///|
/// 自定义覆盖日历条目（如公司年假、地方安排）。
/// workday=true 表示强制上班，false 表示强制休息。
pub struct Override {
  date : Date
  workday : Bool
}

///|
fn uncovered_err(date : Date) -> String {
  "未覆盖年份：" +
  date.year.to_string() +
  "（当前覆盖 2026、2027）"
}

///|
pub fn is_holiday(date : Date) -> Result[Bool, String] {
  if covered_year(date.year) {
    Ok(find_holiday(date) is Some(_))
  } else {
    Err(uncovered_err(date))
  }
}

///|
pub fn holiday_name(date : Date) -> Result[String?, String] {
  if covered_year(date.year) {
    Ok(find_holiday(date))
  } else {
    Err(uncovered_err(date))
  }
}

///|
pub fn is_workday(date : Date) -> Result[Bool, String] {
  is_workday_with(date, [])
}

///|
pub fn is_workday_with(
  date : Date,
  overrides : Array[Override],
) -> Result[Bool, String] {
  for o in overrides {
    if o.date == date {
      return Ok(o.workday)
    }
  }
  if !covered_year(date.year) {
    return Err(uncovered_err(date))
  }
  if is_adjusted_workday(date) {
    return Ok(true)
  }
  if find_holiday(date) is Some(_) {
    return Ok(false)
  }
  Ok(!date.is_weekend())
}

///|
/// 严格晚于 date 的下一个工作日。
pub fn next_workday(date : Date) -> Result[Date, String] {
  add_workdays(date, 1)
}

///|
/// 从 date 起前进 n 个工作日（n 可正可负；n=0 返回 date 本身，
/// 即使当天是休息日）。逐日步进，跨越未覆盖年份时报错。
pub fn add_workdays(date : Date, n : Int32) -> Result[Date, String] {
  if !covered_year(date.year) {
    return Err(uncovered_err(date))
  }
  if n == 0 {
    return Ok(date)
  }
  let step = if n > 0 { 1 } else { -1 }
  let mut remaining = if n > 0 { n } else { -n }
  let mut cur = date
  while remaining > 0 {
    cur = cur.add_days(step)
    match is_workday(cur) {
      Ok(true) => remaining -= 1
      Ok(false) => ()
      Err(e) => return Err(e)
    }
  }
  Ok(cur)
}

///|
/// 闭区间 [start, end] 内的工作日天数。start 晚于 end 时报错。
pub fn count_workdays(start : Date, end : Date) -> Result[Int32, String] {
  if start.to_days() > end.to_days() {
    return Err("起始日期晚于结束日期")
  }
  let mut count = 0
  let mut cur = start
  while cur.to_days() <= end.to_days() {
    match is_workday(cur) {
      Ok(true) => count += 1
      Ok(false) => ()
      Err(e) => return Err(e)
    }
    cur = cur.add_days(1)
  }
  Ok(count)
}
