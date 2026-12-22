# 有限域契约验证

- 实现提交 `639a27acb104e8d701913ee33ca854859bc52d40`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为logfmt 键值日志解析器，支持未加引号值、双引号含空格/转义值与布尔裸键，报告畸形键与未闭合引号的精确列号。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 7 个，为假的有 10 个。
- 输入边界为覆盖普通键值、带空格引号值、未闭合引号、空键名与非法键字符共 24 组样本。
- 契约文件 SHA-256 为 `a6689f16d62ed6914f8107b43d425cb70da46fc315580502827115dadd47f6af`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if p >= n {
                    out.error_col = vs;` 改为 `if false {
                    out.error_col = vs;` 后，第 12 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
