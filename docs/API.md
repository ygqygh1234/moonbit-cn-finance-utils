# API 参考

所有金额以整数「分」(Int64) 传入，避免浮点误差。

| 函数 | 签名 | 说明 |
| --- | --- | --- |
| rmb_uppercase | (Int64) -> String | 人民币大写，负数加「负」 |
| format_amount | (Int64) -> String | 千分位 + 两位小数 |
| parse_amount | (String) -> Int64? | 解析金额字符串，>2位小数返回 None |
| validate_id_card | (String) -> Bool | GB 11643 校验码+出生日期 |
| id_card_birthdate | (String) -> String? | 从合法身份证提取出生日期 |
| validate_bank_card | (String) -> Bool | Luhn 校验，容忍空格/连字符 |
| format_bank_card | (String) -> String | 四位分组显示 |
| mask_bank_card | (String) -> String | 前4后4脱敏 |
| mask_id_card | (String) -> String | 前6后4脱敏 |
