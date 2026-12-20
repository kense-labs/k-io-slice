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
    print("E2E OK");
}
