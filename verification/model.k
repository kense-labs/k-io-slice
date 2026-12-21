import std;
import io_slice from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let buf: const u8[:] = "abcde";
    for blen in 0..4 {
        let slice = buf[0..blen];
        for off in -1..5 {
            for cnt in -1..5 {
                let want = off >= 0 && cnt >= 0 && off <= blen && cnt <= blen - off;
                var v = io_slice::ByteView { .. };
                let rc = io_slice::borrow_range(slice, off, cnt, v);
                var ok = true;
                if want {
                    var ext: u8[>..] = [];
                    if rc != 0 || !v.valid || v.start != off || v.len != cnt { ok = false; }
                    if io_slice::extract_view(slice, v, ext) != 0 || ext[..] != slice[off..off + cnt] { ok = false; }
                } else {
                    if rc == 0 || v.valid { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    var full = io_slice::ByteView { .. };
    let _ = io_slice::borrow_range(buf, 0, 5, full);
    for mid in 0..7 {
        var l = io_slice::ByteView { .. };
        var r = io_slice::ByteView { .. };
        let rc = io_slice::split_at(full, mid, l, r);
        let want_s = mid <= 5;
        var ok = true;
        if want_s {
            var tp = io_slice::ByteView { .. };
            var ts = io_slice::ByteView { .. };
            let _ = io_slice::trim_prefix(full, mid, tp);
            let _ = io_slice::trim_suffix(full, 5 - mid, ts);
            ok = rc == 0 && io_slice::views_equal(buf, r, tp) && io_slice::views_equal(buf, l, ts)
                && io_slice::as_slice(buf, l) == buf[0..mid];
        } else {
            ok = rc == 2 && !l.valid && !r.valid;
        }
        law(k, want_s, rc == 0, ok);
        k += 1;
    }
}
