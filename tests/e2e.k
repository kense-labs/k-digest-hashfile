import std;
import digest_hashfile from "..";

fn main() {
    let h1 = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
    let h2 = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855";
    var manifest = str(h1);
    manifest.append("  a.bin\n");
    manifest.append(h2);
    manifest.append("  b.bin\n");

    var m = digest_hashfile::HashManifest { .. };
    assert(digest_hashfile::verify_manifest(manifest[..], m) == 0 && m.count == 2);
    assert(m.entries[0].path[..] == "a.bin" && m.entries[1].path[..] == "b.bin");

    // find_entry, matches_digest, add_entry, format_manifest
    assert(digest_hashfile::find_entry(m, "b.bin") == 1 && digest_hashfile::find_entry(m, "c.bin") == -1);
    assert(digest_hashfile::matches_digest(m, "a.bin", h1) && !digest_hashfile::matches_digest(m, "a.bin", h2));
    var m2 = digest_hashfile::HashManifest { .. };
    assert(digest_hashfile::add_entry(m2, h1, "a.bin") == 0 && digest_hashfile::add_entry(m2, h2, "b.bin") == 0);
    assert(digest_hashfile::add_entry(m2, h1, "a.bin") == 3);
    var formatted = str("");
    assert(digest_hashfile::format_manifest(m2, formatted) == 0 && formatted[..] == manifest[..]);

    // Non-hex character rejected
    var bad = str(manifest[..]);
    bad[0] = 122; // 'z'
    let rc_b = digest_hashfile::verify_manifest(bad[..], m);
    assert(rc_b == 2 && digest_hashfile::hashfile_diagnostic(rc_b) == "invalid_hex_digest");

    // CRLF, malformed line, unsafe/duplicate paths, capacity exceeded & diagnostics
    var crlf = str(h1);
    crlf.append("  a.bin\r\n");
    assert(digest_hashfile::verify_manifest(crlf[..], m) == 0 && m.count == 1);
    assert(digest_hashfile::verify_manifest("short\n", m) == 1);
    var trav = str(h1);
    trav.append("  ../evil\n");
    assert(digest_hashfile::verify_manifest(trav[..], m) == 3);
    var big = str("");
    var fname: u8[>..] = [];
    fname.append("f00");
    for i in 17 {
        fname[1] = (48 + (i / 10)) as! u8;
        fname[2] = (48 + (i % 10)) as! u8;
        big.append(h1);
        big.append("  ");
        big.append(fname[..]);
        big.push(10);
    }
    assert(digest_hashfile::verify_manifest(big[..], m) == 4);
    assert(digest_hashfile::hashfile_diagnostic(3) == "unsafe_or_duplicate_path");
    assert(digest_hashfile::hashfile_diagnostic(4) == "capacity_exceeded");
    print("E2E OK");
}
