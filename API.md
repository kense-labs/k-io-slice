# 分段视图接口草案

建议导入名为 `io_slice`。以下为讨论用伪签名，未承诺 K ABI。

```text
borrow_range(data, offset, count, out&) -> i64
sub_range(parent, offset, count, out&) -> i64
extract_view(data, v, out&) -> i64
as_slice(data, v) -> const u8[:]
split_at(v, mid, left&, right&) -> i64
trim_prefix(v, n, out&) -> i64
trim_suffix(v, n, out&) -> i64
views_equal(data, a, b) -> bool
slice_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 流分片，首个夹具使用「为分段视图构造最小有效流分片，调用 borrow_range。对照组覆盖空分片、逐字节分片与整段输入」 |
| 成功 | 返回已消费长度与剩余字节，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。容量不足时不覆盖未消费字节 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
