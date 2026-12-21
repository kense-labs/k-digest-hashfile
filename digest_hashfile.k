namespace digest_hashfile;

import std;
import .internal.digest_hashfile_core;

struct HashEntry {
    digest: u8[..64] = "",
    path:   u8[..63] = "",
}

struct HashManifest {
    entries: HashEntry[16] = [HashEntry { .. }; 16],
    count:   i64           = 0,
}

fn hashfile_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_line"; }
    if rc == 2 { return "invalid_hex_digest"; }
    if rc == 3 { return "unsafe_or_duplicate_path"; }
    return "capacity_exceeded";
}

fn verify_manifest(src: const u8[:], out: HashManifest&) -> i64 {
    var next = HashManifest { .. };
    for raw in split(src, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = line[..line.len - 1];
        }
        if line.len == 0 || line[0] == 35 {
            continue;
        }
        if line.len < 67 || line[64] != 32 || line[65] != 32 {
            return 1;
        }
        let hex_part = line[..64];
        let path = line[66..];
        if !digest_hashfile_core::is_hex64(hex_part) {
            return 2;
        }
        if path.len == 0 || path.len > 63 || path[0] == 47 || digest_hashfile_core::_k_find2(path, 46, 46) >= 0 {
            return 3;
        }
        for i in next.count {
            if next.entries[(i) & 15].path[..] == path {
                return 3;
            }
        }
        if next.count >= 16 {
            return 4;
        }
        next.entries[(next.count) & 15] = HashEntry { digest: hex_part, path: path };
        next.count += 1;
    }
    out = next;
    return 0;
}
