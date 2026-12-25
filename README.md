# moonbit-cn-finance-utils

MoonBit 中文财务工具库：人民币大写金额转换、金额格式化、身份证校验、银行卡 Luhn 校验，以及银行卡/身份证脱敏显示。

为 MoonBit 线上开源黑客松 2026–2027（12 月赛）开发的原创项目。所有金额均以整数「分」传入，避免浮点误差，例如 `12345` 表示 123.45 元。

## 功能

| 函数 | 说明 | 示例 |
| --- | --- | --- |
| `rmb_uppercase(cents)` | 人民币大写金额（支票/发票/合同用） | `rmb_uppercase(12345)` → `壹佰贰拾叁元肆角伍分` |
| `format_amount(cents)` | 千分位金额格式化，保留两位小数 | `format_amount(123456789)` → `1,234,567.89` |
| `validate_id_card(id)` | 18 位身份证校验（GB 11643 校验码 + 出生日期合法性） | `validate_id_card("11010519491231002X")` → `true` |
| `validate_bank_card(card)` | 银行卡号 Luhn 校验（容忍空格/连字符） | `validate_bank_card("4242424242424242")` → `true` |
| `mask_bank_card(card)` | 银行卡脱敏显示 | `6222 **** **** 7894` |
| `mask_id_card(id)` | 身份证脱敏显示 | `110105********002X` |

人民币大写转换按四位分组（万/亿/兆/京）处理，正确处理内部零与跨组零，例如：

- `rmb_uppercase(0)` → `零元整`
- `rmb_uppercase(10010)` → `壹佰元壹角整`
- `rmb_uppercase(10001)` → `壹佰元零壹分`
- `rmb_uppercase(100010000)` → `壹佰万零壹佰元整`
- 负数自动加「负」前缀。

## 快速开始

需要 MoonBit 工具链（<https://www.moonbitlang.cn/download>）。

```bash
# 运行示例
moon run cmd/main

# 运行测试
moon test

# 类型检查
moon check
```

示例输出：

```text
=== moonbit-cn-finance-utils 示例 ===
0.00 元 -> 零元整
123.45 元 -> 壹佰贰拾叁元肆角伍分
100.10 元 -> 壹佰元壹角整
100.01 元 -> 壹佰元零壹分
1,234,567.89 元 -> 壹佰贰拾叁万肆仟伍佰陆拾柒元捌角玖分
1,000,100.00 元 -> 壹佰万零壹佰元整
身份证 11010519491231002X 校验: true
身份证脱敏: 110105********002X
银行卡 4242424242424242 校验: true
银行卡脱敏: 6222 **** **** 7894
```

在自己的 MoonBit 项目中使用：

```moonbit
let text = @moonbit-cn-finance-utils.rmb_uppercase(12345)
// text == "壹佰贰拾叁元肆角伍分"
```

## 项目结构

```text
moonbit-cn-finance-utils.mbt        库实现（全部公共 API）
moonbit-cn-finance-utils_test.mbt   黑盒测试（6 组，覆盖零规则/大单位/校验/脱敏）
cmd/main/main.mbt                   可运行示例
moon.mod / moon.pkg                 MoonBit 模块与包配置
.github/workflows/                  CI（moon check / fmt / test）
```

## 参考来源

- 身份证校验码算法：GB 11643《公民身份号码》加权校验规则（权重与校验码对照表为公开标准）。
- 银行卡校验：Luhn 算法（ISO/IEC 7812 公开算法）。
- 人民币大写规则：中国人民银行《支付结算办法》附件中大写金额填写规范（零的读法、角分整的写法）。
- 本项目为原创实现，未移植任何第三方代码；无第三方依赖。

## AI 辅助说明

本项目在开发过程中使用了 AI 编程辅助（代码生成与测试补充），项目目标、功能范围与质量验收由参赛者本人掌握；全部测试均在本地通过（`moon test` 6/6）。

## 许可证

MIT License，见 [LICENSE](LICENSE)。
