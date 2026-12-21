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
