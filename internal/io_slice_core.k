namespace io_slice_core;
import std;

fn copy_span(data: const u8[:], start: i64, len: i64, out: u8[>..]&) {
    for i in len {
        out.push(data[start + i]);
    }
}

fn check_sub(parent_len: i64, off: i64, cnt: i64) -> bool {
    if off < 0 || cnt < 0 || off > parent_len { return false; }
    return cnt <= parent_len - off;
}
