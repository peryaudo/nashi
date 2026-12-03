// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_init_string_ascii_pairs_length_12(_ r: Recorder) {
    func make(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    // rows[c1]: character c2 is "1" when 12 units, all "a" but c1 and then c2 (each U+0000
    // to U+007F) as the last two, make an NSMutableString.
    let prefix = String(repeating: "a", count: 10)
    var rows: [String] = []
    for c1 in 0...0x7F {
        var line = ""
        for c2 in 0...0x7F {
            line += make(prefix + sc(c1) + sc(c2)) is NSMutableString ? "1" : "0"
        }
        rows.append(line)
    }
    r.record("rows", rows)
}
