# 有限域契约验证

- 实现提交 `4eb8d55b0faa7be6d088462caaa535ea0917d7b0`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有界分段字节视图，支持从原始缓冲安全借用子区间并组合嵌套切片，防止负偏移、越界与长度溢出。
- [独立判据及枚举](model.k) 生成 144 个观察值，期望为真的有 20 个，为假的有 124 个。
- 输入边界为缓冲长度 0..5、偏移 -1..6、长度 -1..6 的全组合，核对视图边界与嵌套字节提取一致性。
- 契约文件 SHA-256 为 `7a3c369274ea4b451d11b52b2c269ef6ac7acad73b7d453b1663f8540d548b98`。

## 结果

```text
states: 287 generated, 144 distinct, 0 left on queue, depth 2
actions (times enabled): Done=143 Evaluate=143
VERDICT: PASS
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if count > data.len - offset` 改为 `if count >= data.len - offset` 后，第 7 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
