namespace io_slice_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn copy_span(data: const u8[:], start: i64, len: i64, out: u8[>..]&) {
    if len > 0 && start >= 0 && start <= data.len && len <= data.len - start {
        out.append(data[start..start + len]);
    }
}

inline fn check_sub(parent_len: i64, off: i64, cnt: i64) -> bool {
    if off < 0 || cnt < 0 || off > parent_len { return false; }
    return cnt <= parent_len - off;
}
