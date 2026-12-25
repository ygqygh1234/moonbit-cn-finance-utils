///|
/// Runnable example for moonbit-cn-finance-utils.
/// Run with `moon run cmd/main` from the project root.
fn main {
  println("=== moonbit-cn-finance-utils 示例 ===")
  let amounts : Array[Int64] = [0, 12345, 10010, 10001, 123456789, 100010000]
  for cents in amounts {
    println(
      @lib.format_amount(cents) + " 元 -> " + @lib.rmb_uppercase(cents),
    )
  }
  println("身份证 11010519491231002X 校验: " +
    @lib.validate_id_card("11010519491231002X").to_string())
  println("身份证脱敏: " + @lib.mask_id_card("11010519491231002X"))
  println("银行卡 4242424242424242 校验: " +
    @lib.validate_bank_card("4242424242424242").to_string())
  println("银行卡脱敏: " + @lib.mask_bank_card("6222021234567894"))
}
