# 有限域契约验证

- 实现提交 `1ddcc6d00e7194cae3441572fc975a4a73ed6c78`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有界分段字节视图，支持从原始缓冲安全借用子区间并组合嵌套切片，防止负偏移、越界与长度溢出。
- [独立判据及枚举](model.k) 生成 151 个观察值，期望为真的有 26 个，为假的有 125 个。
- 输入边界为缓冲长度 0..5、偏移 -1..6、长度 -1..6 的全组合，核对视图边界与嵌套字节提取一致性。
- 契约文件 SHA-256 为 `4804d547ea2aeecbfb977f57a61bbccc51d27ee3ac4cb8413eee4defc39ba88f`。

## 结果

```text
states: 301 generated, 151 distinct, 0 left on queue, depth 2
actions (times enabled): Done=150 Evaluate=150
VERDICT: PASS
states: 303 generated, 152 distinct, 0 left on queue, depth 2
actions (times enabled): Done=151 Evaluate=151
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if count > data.len - offset` 改为 `if count >= data.len - offset` 后，第 7 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
