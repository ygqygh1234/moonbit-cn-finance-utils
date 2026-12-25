///|
test "rmb_uppercase basic amounts" {
  assert_eq(@moonbit-cn-finance-utils.rmb_uppercase(0), "零元整")
  assert_eq(@moonbit-cn-finance-utils.rmb_uppercase(100), "壹元整")
  assert_eq(@moonbit-cn-finance-utils.rmb_uppercase(1000), "壹拾元整")
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(12345),
    "壹佰贰拾叁元肆角伍分",
  )
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(10010),
    "壹佰元壹角整",
  )
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(10001),
    "壹佰元零壹分",
  )
  assert_eq(@moonbit-cn-finance-utils.rmb_uppercase(50), "零元伍角整")
  assert_eq(@moonbit-cn-finance-utils.rmb_uppercase(5), "零元零伍分")
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(-12345),
    "负壹佰贰拾叁元肆角伍分",
  )
}

///|
test "rmb_uppercase zero rules and big units" {
  // 1,000,000 yuan
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(100000000),
    "壹佰万元整",
  )
  // 1,000,100 yuan
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(100010000),
    "壹佰万零壹佰元整",
  )
  // 10,010 yuan
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(1001000),
    "壹万零壹拾元整",
  )
  // 100,000,001 yuan
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(10000000100),
    "壹亿零壹元整",
  )
  // 1,234,567.89 yuan
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(123456789),
    "壹佰贰拾叁万肆仟伍佰陆拾柒元捌角玖分",
  )
  // 101 yuan: internal zero
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(10100),
    "壹佰零壹元整",
  )
  // 1001 yuan
  assert_eq(
    @moonbit-cn-finance-utils.rmb_uppercase(100100),
    "壹仟零壹元整",
  )
}

///|
test "format_amount" {
  assert_eq(@moonbit-cn-finance-utils.format_amount(0), "0.00")
  assert_eq(@moonbit-cn-finance-utils.format_amount(5), "0.05")
  assert_eq(@moonbit-cn-finance-utils.format_amount(50), "0.50")
  assert_eq(@moonbit-cn-finance-utils.format_amount(123456789), "1,234,567.89")
  assert_eq(@moonbit-cn-finance-utils.format_amount(100000000), "1,000,000.00")
  assert_eq(@moonbit-cn-finance-utils.format_amount(-500), "-5.00")
  assert_eq(@moonbit-cn-finance-utils.format_amount(-1234567), "-12,345.67")
}

///|
test "validate_id_card" {
  // Classic GB 11643 example with check character X.
  assert_true(@moonbit-cn-finance-utils.validate_id_card("11010519491231002X"))
  assert_true(@moonbit-cn-finance-utils.validate_id_card("11010519491231002x"))
  // Wrong checksum.
  assert_false(@moonbit-cn-finance-utils.validate_id_card("110105194912310021"))
  // Too short / non-digit / impossible birthdate.
  assert_false(@moonbit-cn-finance-utils.validate_id_card("11010519491231002"))
  assert_false(@moonbit-cn-finance-utils.validate_id_card("1101051949123100AX"))
  assert_false(@moonbit-cn-finance-utils.validate_id_card("11010519491331002X"))
  assert_false(@moonbit-cn-finance-utils.validate_id_card(""))
}

///|
test "validate_bank_card" {
  assert_true(@moonbit-cn-finance-utils.validate_bank_card("4242424242424242"))
  assert_true(
    @moonbit-cn-finance-utils.validate_bank_card("4111 1111 1111 1111"),
  )
  assert_true(@moonbit-cn-finance-utils.validate_bank_card("378282246310005"))
  assert_false(@moonbit-cn-finance-utils.validate_bank_card("4242424242424241"))
  assert_false(@moonbit-cn-finance-utils.validate_bank_card("1234567890123456"))
  assert_false(@moonbit-cn-finance-utils.validate_bank_card("4242-4242"))
  assert_false(@moonbit-cn-finance-utils.validate_bank_card("424242424242424a"))
  assert_false(@moonbit-cn-finance-utils.validate_bank_card(""))
}

///|
test "masking helpers" {
  assert_eq(
    @moonbit-cn-finance-utils.mask_bank_card("6222021234567894"),
    "6222 **** **** 7894",
  )
  assert_eq(@moonbit-cn-finance-utils.mask_bank_card("123"), "****")
  assert_eq(
    @moonbit-cn-finance-utils.mask_id_card("11010519491231002X"),
    "110105********002X",
  )
  assert_eq(@moonbit-cn-finance-utils.mask_id_card("123"), "****")
}
