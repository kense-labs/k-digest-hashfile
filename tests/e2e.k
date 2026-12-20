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

    // Non-hex character rejected
    var bad = str(manifest[..]);
    bad[0] = 122; // 'z'
    let rc_b = digest_hashfile::verify_manifest(bad[..], m);
    assert(rc_b == 2 && digest_hashfile::hashfile_diagnostic(rc_b) == "invalid_hex_digest");
    print("E2E OK");
}
