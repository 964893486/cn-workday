///|
/// 中国法定节假日与调休数据（2026 / 2027）。
///
/// 数据来源（逐条标注）：
/// - 2026 年：《国务院办公厅关于2026年部分节假日安排的通知》
///   国办发明电〔2025〕7号，2025-11-04 发布。
/// - 2027 年：《国务院办公厅关于2027年部分节假日安排的通知》
///   国办发明电〔2026〕10号，2026-11-05 发布。
///
/// 日期编码为 YYYYMMDD 整数。holiday_ranges 为放假区间（含首尾），
/// adjusted_workdays 为调休上班日（周末改为上班）。

///|
pub struct HolidayRange {
  start_code : Int32
  end_code : Int32
  name : String
}

///|
/// 覆盖年份。未覆盖年份的查询明确报错，不按周末静默猜测。
pub fn covered_year(year : Int32) -> Bool {
  year == 2026 || year == 2027
}

///|
pub let holiday_ranges : Array[HolidayRange] = [
  // ---- 2026（国办发明电〔2025〕7号）----
  // 元旦：1月1日至3日放假调休
  { start_code: 20260101, end_code: 20260103, name: "元旦", },
  // 春节：2月15日至23日放假调休
  { start_code: 20260215, end_code: 20260223, name: "春节", },
  // 清明节：4月4日至6日放假
  { start_code: 20260404, end_code: 20260406, name: "清明节", },
  // 劳动节：5月1日至5日放假调休
  { start_code: 20260501, end_code: 20260505, name: "劳动节", },
  // 端午节：6月19日至21日放假
  { start_code: 20260619, end_code: 20260621, name: "端午节", },
  // 中秋节：9月25日至27日放假
  { start_code: 20260925, end_code: 20260927, name: "中秋节", },
  // 国庆节：10月1日至7日放假调休
  { start_code: 20261001, end_code: 20261007, name: "国庆节", },
  // ---- 2027（国办发明电〔2026〕10号）----
  // 元旦：1月1日至3日放假
  { start_code: 20270101, end_code: 20270103, name: "元旦", },
  // 春节：2月5日（除夕）至13日放假调休
  { start_code: 20270205, end_code: 20270213, name: "春节", },
  // 清明节：4月3日至5日放假
  { start_code: 20270403, end_code: 20270405, name: "清明节", },
  // 劳动节：5月1日至5日放假调休
  { start_code: 20270501, end_code: 20270505, name: "劳动节", },
  // 端午节：6月9日放假（逢周三只放当日）
  { start_code: 20270609, end_code: 20270609, name: "端午节", },
  // 中秋节：9月15日放假（逢周三只放当日）
  { start_code: 20270915, end_code: 20270915, name: "中秋节", },
  // 国庆节：10月1日至7日放假调休
  { start_code: 20271001, end_code: 20271007, name: "国庆节", },
]

///|
pub let adjusted_workdays : Array[Int32] = [
  // 2026（国办发明电〔2025〕7号）：1月4日、2月14日、2月28日、
  // 5月9日、9月20日、10月10日上班
  20260104, 20260214, 20260228, 20260509, 20260920, 20261010,
  // 2027（国办发明电〔2026〕10号）：1月31日、2月14日、5月8日、
  // 9月26日、10月9日上班
  20270131, 20270214, 20270508, 20270926, 20271009,
]

///|
pub fn find_holiday(date : Date) -> String? {
  let code = date.code()
  for range in holiday_ranges {
    if code >= range.start_code && code <= range.end_code {
      return Some(range.name)
    }
  }
  None
}

///|
pub fn is_adjusted_workday(date : Date) -> Bool {
  adjusted_workdays.contains(date.code())
}
