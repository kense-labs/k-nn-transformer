# 有限域契约验证

- 实现提交 `4e5c4e791cc7cfc7b55ed2269d2779598706a88f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为完整单层 Transformer 序列变换块（残差层归一化 + 自注意力 + ReLU FFN），保持输入输出张量形状一致。
- [独立判据及枚举](model.k) 生成 8 个观察值，期望为真的有 3 个，为假的有 5 个。
- 输入边界为序列长度、隐藏维数与层归一化正 eps 共 24 组状态。
- 契约文件 SHA-256 为 `56d0dd2f3e64f0d5dd01a81dd9f311a5eeb1c1c7d3d5126258b781b13249db06`。

## 结果

```text
states: 15 generated, 8 distinct, 0 left on queue, depth 2
actions (times enabled): Done=7 Evaluate=7
VERDICT: PASS
states: 17 generated, 9 distinct, 0 left on queue, depth 2
actions (times enabled): Done=8 Evaluate=8
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if seq < 1 || seq > 4 || dim < 1 || dim > 4 || eps <= 0.0 {` 改为 `    if seq < 1 || seq >= 4 || dim < 1 || dim > 4 || eps <= 0.0 {` 后，第 7 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
