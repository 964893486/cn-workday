///|
/// cn-workday CLI
///   cn-workday check YYYY-MM-DD        查询某天是否上班
///   cn-workday add YYYY-MM-DD N        N 个工作日后的日期（N 可负）
///   cn-workday count START END         闭区间工作日天数

///|
fn usage() -> Unit {
  println("用法：")
  println("  cn-workday check YYYY-MM-DD")
  println("  cn-workday add YYYY-MM-DD N")
  println("  cn-workday count YYYY-MM-DD YYYY-MM-DD")
}

///|
fn parse_int(s : String) -> Int32? {
  let mut i = 0
  let mut neg = false
  if s.length() > 0 && s[0] == '-' {
    neg = true
    i = 1
  }
  if i >= s.length() {
    return None
  }
  let mut value = 0
  while i < s.length() {
    let d = s[i].to_int() - '0'.to_int()
    if d < 0 || d > 9 {
      return None
    }
    value = value * 10 + d
    i += 1
  }
  Some(if neg { -value } else { value })
}

///|
fn fail(msg : String) -> Unit {
  println("错误：" + msg)
}

///|
fn run(args : Array[String]) -> Unit {
  if args.length() < 2 {
    usage()
    return
  }
  match args[1] {
    "check" if args.length() == 3 =>
      match @workday.parse_date(args[2]) {
        Ok(date) =>
          match @workday.is_workday(date) {
            Ok(true) => println(date.to_string() + " 上班")
            Ok(false) =>
              match @workday.holiday_name(date) {
                Ok(Some(name)) =>
                  println(date.to_string() + " 休息（" + name + "）")
                _ => println(date.to_string() + " 休息（周末）")
              }
            Err(e) => fail(e)
          }
        Err(e) => fail(e)
      }
    "add" if args.length() == 4 =>
      match (@workday.parse_date(args[2]), parse_int(args[3])) {
        (Ok(date), Some(n)) =>
          match @workday.add_workdays(date, n) {
            Ok(result) => println(result.to_string())
            Err(e) => fail(e)
          }
        (Err(e), _) => fail(e)
        _ => fail("N 应为整数：" + args[3])
      }
    "count" if args.length() == 4 =>
      match (@workday.parse_date(args[2]), @workday.parse_date(args[3])) {
        (Ok(start), Ok(end)) =>
          match @workday.count_workdays(start, end) {
            Ok(n) => println(n.to_string())
            Err(e) => fail(e)
          }
        (Err(e), _) => fail(e)
        (_, Err(e)) => fail(e)
      }
    _ => usage()
  }
}

///|
fn main {
  run(@env.args())
}
