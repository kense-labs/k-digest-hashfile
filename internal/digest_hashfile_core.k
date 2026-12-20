namespace digest_hashfile_core;

import std;

fn is_hex64(s: const u8[:]) -> bool {
    if s.len != 64 {
        return false;
    }
    for i in 64 {
        let b = s[i];
        let ok = (b >= 48 && b <= 57) || (b >= 97 && b <= 102);
        if !ok {
            return false;
        }
    }
    return true;
}
