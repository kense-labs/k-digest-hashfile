namespace digest_hashfile_core;

import std;

inline fn _k_find2(s: const u8[:], c0: u8, c1: u8) -> i64 {
    var i: i64 = 0;
    while i + 1 < s.len { if s[i] == c0 && s[i + 1] == c1 { return i; } i += 1; }
    return -1;
}
inline fn is_hex64(s: const u8[:]) -> bool {
    for i in 64 {
        let b = s[i];
        let ok = (b >= 48 && b <= 57) || (b >= 97 && b <= 102);
        if !ok {
            return false;
        }
    }
    return true;
}
