///|
/// moonbit-cn-finance-utils
///
/// A small Chinese finance utility library written in MoonBit:
/// - RMB amount in Chinese uppercase characters （人民币大写金额）
/// - Amount formatting with thousand separators （金额格式化）
/// - Chinese resident ID card validation （身份证校验， GB 11643)
/// - Bank card number validation via the Luhn algorithm （银行卡校验）
///
/// All monetary amounts are passed as integer cents （分） to avoid
/// floating-point rounding errors. For example, 12345 means 123.45 yuan.

///|
let digits_upper : Array[String] = [
  "零", "壹", "贰", "叁", "肆", "伍", "陆", "柒", "捌", "玖",
]

///|
let small_units : Array[String] = ["", "拾", "佰", "仟"]

///|
let big_units : Array[String] = ["", "万", "亿", "兆", "京"]

///|
/// Convert one 4-digit group (0..9999) to uppercase characters,
/// without the big unit. Returns "" for a zero group.
fn group_to_uppercase(group : Int64) -> String {
  if group == 0 {
    return ""
  }
  let mut result = ""
  let mut zero_pending = false
  let mut divisor : Int64 = 1000
  for pos = 3; pos >= 0; pos = pos - 1 {
    let digit = (group / divisor % 10).to_int()
    if digit == 0 {
      zero_pending = true
    } else {
      if zero_pending && result != "" {
        result = result + "零"
      }
      zero_pending = false
      result = result + digits_upper[digit] + small_units[pos]
    }
    divisor = divisor / 10
  }
  result
}

///|
/// Convert an integer yuan amount to Chinese uppercase characters,
/// without the trailing 元. Zero yuan returns 零.
fn yuan_to_uppercase(yuan : Int64) -> String {
  if yuan == 0 {
    return "零"
  }
  let groups : Array[Int64] = []
  let mut rest = yuan
  while rest > 0 {
    groups.push(rest % 10000)
    rest = rest / 10000
  }
  let mut result = ""
  let mut zero_group_pending = false
  for idx = groups.length() - 1; idx >= 0; idx = idx - 1 {
    let group = groups[idx]
    if group == 0 {
      zero_group_pending = true
    } else {
      if result != "" && (zero_group_pending || group < 1000) {
        result = result + "零"
      }
      zero_group_pending = false
      result = result + group_to_uppercase(group) + big_units[idx]
    }
  }
  result
}

///|
/// Convert an amount in cents （分） to the Chinese uppercase form used
/// on cheques, invoices and contracts.
///
/// Examples:
/// - `rmb_uppercase(0)` is 零元整
/// - `rmb_uppercase(12345)` is 壹佰贰拾叁元肆角伍分
/// - `rmb_uppercase(10010)` is 壹佰元壹角整
/// - `rmb_uppercase(10001)` is 壹佰元零壹分
/// - Negative amounts are prefixed with 负.
pub fn rmb_uppercase(cents : Int64) -> String {
  if cents < 0 {
    return "负" + rmb_uppercase(-cents)
  }
  let yuan = cents / 100
  let jiao = (cents / 10 % 10).to_int()
  let fen = (cents % 10).to_int()
  let mut result = yuan_to_uppercase(yuan) + "元"
  if jiao == 0 && fen == 0 {
    result = result + "整"
  } else if fen == 0 {
    result = result + digits_upper[jiao] + "角整"
  } else if jiao == 0 {
    result = result + "零" + digits_upper[fen] + "分"
  } else {
    result = result + digits_upper[jiao] + "角" + digits_upper[fen] + "分"
  }
  result
}

///|
/// Format an amount in cents （分） with thousand separators and exactly
/// two decimal places.
///
/// Examples:
/// - `format_amount(0)` is "0.00"
/// - `format_amount(123456789)` is "1,234,567.89"
/// - `format_amount(-500)` is "-5.00"
pub fn format_amount(cents : Int64) -> String {
  let sign = if cents < 0 { "-" } else { "" }
  let abs_cents = if cents < 0 { -cents } else { cents }
  let yuan = abs_cents / 100
  let frac = (abs_cents % 100).to_int()
  let yuan_str = yuan.to_string()
  let mut grouped = ""
  let len = yuan_str.length()
  for i = 0; i < len; i = i + 1 {
    if i > 0 && (len - i) % 3 == 0 {
      grouped = grouped + ","
    }
    grouped = grouped + yuan_str[i:i + 1].to_owned()
  }
  let frac_str = if frac < 10 {
    "0" + frac.to_string()
  } else {
    frac.to_string()
  }
  sign + grouped + "." + frac_str
}

///|
/// Parse a run of ASCII digits starting at `start` with `count` digits.
/// Returns -1 if any character is not a digit.
fn parse_digits(s : String, start : Int32, count : Int32) -> Int32 {
  let mut value = 0
  for i = 0; i < count; i = i + 1 {
    let c = s[start + i]
    if c < '0' || c > '9' {
      return -1
    }
    value = value * 10 + (c.to_int() - '0'.to_int())
  }
  value
}

///|
fn is_leap_year(year : Int32) -> Bool {
  (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
}

///|
/// Validate an 18-digit Chinese resident ID card number according to
/// GB 11643: format, birthdate sanity, and the weighted checksum.
/// The check character may be a digit, 'X' or 'x'.
pub fn validate_id_card(id : String) -> Bool {
  if id.length() != 18 {
    return false
  }
  for i = 0; i < 17; i = i + 1 {
    let c = id[i]
    if c < '0' || c > '9' {
      return false
    }
  }
  let year = parse_digits(id, 6, 4)
  let month = parse_digits(id, 10, 2)
  let day = parse_digits(id, 12, 2)
  if year < 1900 || year > 2099 || month < 1 || month > 12 || day < 1 {
    return false
  }
  let days_in_month = match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    _ => if is_leap_year(year) { 29 } else { 28 }
  }
  if day > days_in_month {
    return false
  }
  let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
  let mut sum = 0
  for i = 0; i < 17; i = i + 1 {
    sum = sum + (id[i].to_int() - '0'.to_int()) * weights[i]
  }
  let check_codes = "10X98765432"
  let expected = check_codes[sum % 11]
  let actual = id[17]
  actual == expected || (expected == 'X' && actual == 'x')
}

///|
/// Validate a bank card number with the Luhn algorithm.
/// Spaces and hyphens are ignored. Length must be 12..19 digits.
pub fn validate_bank_card(card : String) -> Bool {
  let digits : Array[Int32] = []
  for i = 0; i < card.length(); i = i + 1 {
    let c = card[i]
    if c == ' ' || c == '-' {
      continue
    }
    if c < '0' || c > '9' {
      return false
    }
    digits.push(c.to_int() - '0'.to_int())
  }
  if digits.length() < 12 || digits.length() > 19 {
    return false
  }
  let mut sum = 0
  let mut double = false
  for i = digits.length() - 1; i >= 0; i = i - 1 {
    let mut d = digits[i]
    if double {
      d = d * 2
      if d > 9 {
        d = d - 9
      }
    }
    sum = sum + d
    double = !double
  }
  sum % 10 == 0
}

///|
/// Mask a bank card number for display, keeping the first 4 and
/// last 4 digits: "6222 **** **** 7894".
pub fn mask_bank_card(card : String) -> String {
  let mut digits = ""
  for i = 0; i < card.length(); i = i + 1 {
    let c = card[i]
    if c >= '0' && c <= '9' {
      digits = digits + card[i:i + 1].to_owned()
    }
  }
  if digits.length() < 8 {
    return "****"
  }
  let mut head = ""
  let mut tail = ""
  for i = 0; i < 4; i = i + 1 {
    head = head + digits[i:i + 1].to_owned()
    let tail_idx = digits.length() - 4 + i
    tail = tail + digits[tail_idx:tail_idx + 1].to_owned()
  }
  head + " **** **** " + tail
}

///|
/// Mask a Chinese ID card number for display, keeping the first 6
/// and last 4 characters: "110105********002X".
pub fn mask_id_card(id : String) -> String {
  if id.length() != 18 {
    return "****"
  }
  let mut result = ""
  for i = 0; i < 6; i = i + 1 {
    result = result + id[i:i + 1].to_owned()
  }
  result = result + "********"
  for i = 14; i < 18; i = i + 1 {
    result = result + id[i:i + 1].to_owned()
  }
  result
}
