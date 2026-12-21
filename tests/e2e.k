import std;
import io_slice from "..";

fn main() {
    let raw: const u8[:] = "hello-kense";
    var v = io_slice::ByteView { .. };
    // 01: valid range + nested sub-range
    assert(io_slice::borrow_range(raw, 6, 5, v) == 0 && v.valid && v.start == 6 && v.len == 5);
    var sub = io_slice::ByteView { .. };
    assert(io_slice::sub_range(v, 1, 3, sub) == 0);
    var out: u8[>..] = [];
    assert(io_slice::extract_view(raw, sub, out) == 0 && out[..] == "ens");

    // 02: out of bounds diagnostic
    let rc_oob = io_slice::borrow_range(raw, 8, 5, v);
    assert(rc_oob == 2 && !v.valid && io_slice::slice_diagnostic(rc_oob) == "slice out of bounds");

    // 03: zero-length slice at exact end
    assert(io_slice::borrow_range(raw, 11, 0, v) == 0 && v.len == 0 && v.valid);

    // 04: negative range, offset past end, invalid extract_view & diagnostics
    let rc_neg = io_slice::borrow_range(raw, -1, 2, v);
    assert(rc_neg == 1 && !v.valid);
    assert(io_slice::slice_diagnostic(0) == "ok");
    assert(io_slice::slice_diagnostic(rc_neg) == "negative offset or length");
    assert(io_slice::borrow_range(raw, 20, 1, v) == 2 && !v.valid);
    var bad_out: u8[>..] = [];
    assert(io_slice::extract_view(raw, v, bad_out) == 2);

    // 05: as_slice, split_at, trim_prefix, trim_suffix, views_equal
    var full = io_slice::ByteView { .. };
    assert(io_slice::borrow_range(raw, 0, raw.len, full) == 0);
    var lhs = io_slice::ByteView { .. };
    var rhs = io_slice::ByteView { .. };
    assert(io_slice::split_at(full, 5, lhs, rhs) == 0);
    assert(io_slice::as_slice(raw, lhs) == "hello" && io_slice::as_slice(raw, rhs) == "-kense");
    var tp = io_slice::ByteView { .. };
    var ts = io_slice::ByteView { .. };
    assert(io_slice::trim_prefix(rhs, 1, tp) == 0 && io_slice::as_slice(raw, tp) == "kense");
    assert(io_slice::trim_suffix(lhs, 2, ts) == 0 && io_slice::as_slice(raw, ts) == "hel");
    var eq_a = io_slice::ByteView { .. };
    var eq_b = io_slice::ByteView { .. };
    assert(io_slice::borrow_range("abab", 0, 2, eq_a) == 0 && io_slice::borrow_range("abab", 2, 2, eq_b) == 0);
    assert(io_slice::views_equal("abab", eq_a, eq_b));
    print("E2E OK");
}
