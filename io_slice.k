namespace io_slice;
import std;
import .internal.io_slice_core;

struct ByteView {
    start: i64  = 0,
    len:   i64  = 0,
    valid: bool = false,
}

inline fn slice_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "negative offset or length"; }
    return "slice out of bounds";
}

inline fn borrow_range(data: const u8[:], offset: i64, count: i64, out: ByteView&) -> i64 {
    out = ByteView { .. };
    if offset < 0 || count < 0 {
        return 1;
    }
    if offset > data.len {
        return 2;
    }
    if count > data.len - offset {
        return 2;
    }
    out = ByteView { start: offset, len: count, valid: true };
    return 0;
}

inline fn sub_range(parent: ByteView, offset: i64, count: i64, out: ByteView&) -> i64 {
    out = ByteView { .. };
    if !parent.valid || offset < 0 || count < 0 { return 1; }
    if !io_slice_core::check_sub(parent.len, offset, count) { return 2; }
    out = ByteView { start: parent.start + offset, len: count, valid: true };
    return 0;
}

inline fn extract_view(data: const u8[:], v: ByteView, out: u8[>..]&) -> i64 {
    if !v.valid || v.start < 0 || v.len < 0 || v.start > data.len || v.len > data.len - v.start {
        return 2;
    }
    io_slice_core::copy_span(data, v.start, v.len, out);
    return 0;
}

inline fn as_slice(data: const u8[:], v: ByteView) -> const u8[:] {
    if !v.valid || v.start < 0 || v.len < 0 || v.start > data.len || v.len > data.len - v.start {
        return "";
    }
    return data[v.start..v.start + v.len];
}

inline fn split_at(v: ByteView, mid: i64, left: ByteView&, right: ByteView&) -> i64 {
    left = ByteView { .. };
    right = ByteView { .. };
    if !v.valid || mid < 0 { return 1; }
    if mid > v.len { return 2; }
    left = ByteView { start: v.start, len: mid, valid: true };
    right = ByteView { start: v.start + mid, len: v.len - mid, valid: true };
    return 0;
}

inline fn trim_prefix(v: ByteView, n: i64, out: ByteView&) -> i64 {
    out = ByteView { .. };
    if !v.valid || n < 0 { return 1; }
    if n > v.len { return 2; }
    out = ByteView { start: v.start + n, len: v.len - n, valid: true };
    return 0;
}

inline fn trim_suffix(v: ByteView, n: i64, out: ByteView&) -> i64 {
    out = ByteView { .. };
    if !v.valid || n < 0 { return 1; }
    if n > v.len { return 2; }
    out = ByteView { start: v.start, len: v.len - n, valid: true };
    return 0;
}

inline fn views_equal(data: const u8[:], a: ByteView, b: ByteView) -> bool {
    if !a.valid || !b.valid || a.len != b.len { return false; }
    if a.start < 0 || a.start > data.len || a.len > data.len - a.start { return false; }
    if b.start < 0 || b.start > data.len || b.len > data.len - b.start { return false; }
    return data[a.start..a.start + a.len] == data[b.start..b.start + b.len];
}
