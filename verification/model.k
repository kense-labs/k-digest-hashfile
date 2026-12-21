import std;
import digest_hashfile from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let good_hex = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
    var idx: i64 = 0;
    for hex_ok in 2 {
        for sep_ok in 2 {
            for path_ok in 2 {
                for dup in 2 {
                    var s = str(good_hex);
                    if hex_ok == 0 { s[3] = 103; } // 'g' invalid hex
                    s.append(if sep_ok == 1 { "  " } else { " " });
                    s.append(if path_ok == 1 { "f1.bin" } else { "../f1.bin" });
                    if dup == 1 {
                        s.append("\n");
                        s.append(good_hex);
                        s.append("  f1.bin");
                    }
                    let expected = hex_ok == 1 && sep_ok == 1 && path_ok == 1 && dup == 0;
                    var m = digest_hashfile::HashManifest { .. };
                    let rc = digest_hashfile::verify_manifest(s[..], m);
                    let actual = rc == 0;
                    let post = if expected { m.count == 1 && m.entries[0].path[..] == "f1.bin" } else { m.count == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
    var m2 = digest_hashfile::HashManifest { .. };
    let arc = digest_hashfile::add_entry(m2, good_hex, "f1.bin");
    var fmt = str("");
    let frc = digest_hashfile::format_manifest(m2, fmt);
    law(idx, true, arc == 0 && frc == 0, digest_hashfile::find_entry(m2, "f1.bin") == 0 && digest_hashfile::matches_digest(m2, "f1.bin", good_hex) && fmt.len == 73);
}
