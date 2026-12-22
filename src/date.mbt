///|
/// 日期类型与基础历法计算（公历）。
/// 不依赖任何第三方库；星期与天数换算使用 civil-from-days 算法。

///|
#derive(Eq, Debug)
pub struct Date {
  year : Int32
  month : Int32
  day : Int32
}

///|
pub fn Date::new(year : Int32, month : Int32, day : Int32) -> Date {
  { year, month, day, }
}

///|
pub fn is_leap_year(year : Int32) -> Bool {
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}

///|
pub fn days_in_month(year : Int32, month : Int32) -> Int32 {
  match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if is_leap_year(year) { 29 } else { 28 }
    _ => 0
  }
}

///|
pub fn Date::is_valid(self : Date) -> Bool {
  self.month >= 1 &&
  self.month <= 12 &&
  self.day >= 1 &&
  self.day <= days_in_month(self.year, self.month)
}

///|
/// 距 1970-01-01 的天数（Howard Hinnant days_from_civil）。
pub fn Date::to_days(self : Date) -> Int32 {
  let y = if self.month <= 2 { self.year - 1 } else { self.year }
  let era = (if y >= 0 { y } else { y - 399 }) / 400
  let yoe = y - era * 400
  let mp = if self.month > 2 { self.month - 3 } else { self.month + 9 }
  let doy = (153 * mp + 2) / 5 + self.day - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe - 719468
}

///|
/// to_days 的逆运算（civil_from_days）。
pub fn date_from_days(z0 : Int32) -> Date {
  let z = z0 + 719468
  let era = (if z >= 0 { z } else { z - 146096 }) / 146097
  let doe = z - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let y = yoe + era * 400
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let day = doy - (153 * mp + 2) / 5 + 1
  let month = if mp < 10 { mp + 3 } else { mp - 9 }
  let year = if month <= 2 { y + 1 } else { y }
  { year, month, day, }
}

///|
pub fn Date::add_days(self : Date, n : Int32) -> Date {
  date_from_days(self.to_days() + n)
}

///|
/// 星期：0=周日，1=周一，…，6=周六。1970-01-01 为周四。
pub fn Date::weekday(self : Date) -> Int32 {
  let r = (self.to_days() + 4) % 7
  if r < 0 {
    r + 7
  } else {
    r
  }
}

///|
pub fn Date::is_weekend(self : Date) -> Bool {
  let w = self.weekday()
  w == 0 || w == 6
}

///|
/// 编码为 YYYYMMDD 整数，便于与日历数据表比较。
pub fn Date::code(self : Date) -> Int32 {
  self.year * 10000 + self.month * 100 + self.day
}

///|
fn pad2(n : Int32) -> String {
  if n < 10 {
    "0" + n.to_string()
  } else {
    n.to_string()
  }
}

///|
pub fn Date::to_string(self : Date) -> String {
  self.year.to_string() + "-" + pad2(self.month) + "-" + pad2(self.day)
}

///|
fn digit_at(s : String, i : Int32) -> Int32 {
  s[i].to_int() - '0'.to_int()
}

///|
/// 解析 "YYYY-MM-DD"，格式或日期不合法时返回 Err。
pub fn parse_date(s : String) -> Result[Date, String] {
  if s.length() != 10 || s[4] != '-' || s[7] != '-' {
    return Err("日期格式应为 YYYY-MM-DD：" + s)
  }
  for i in [0, 1, 2, 3, 5, 6, 8, 9] {
    let d = digit_at(s, i)
    if d < 0 || d > 9 {
      return Err("日期格式应为 YYYY-MM-DD：" + s)
    }
  }
  let year = digit_at(s, 0) * 1000 +
    digit_at(s, 1) * 100 +
    digit_at(s, 2) * 10 +
    digit_at(s, 3)
  let month = digit_at(s, 5) * 10 + digit_at(s, 6)
  let day = digit_at(s, 8) * 10 + digit_at(s, 9)
  let date : Date = { year, month, day, }
  if date.is_valid() {
    Ok(date)
  } else {
    Err("不是合法日期：" + s)
  }
}
