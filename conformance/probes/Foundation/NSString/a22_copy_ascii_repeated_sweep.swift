// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_copy_ascii_repeated_sweep(_ r: Recorder) {
    func make(_ s: String) -> NSString { NSMutableString(string: s).copy() as! NSString }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    // rows[L - 1]: character c is "1" when L copies of the code unit c (U+0000 to U+007F)
    // make an NSMutableString.
    var rows: [String] = []
    for length in 1...16 {
        var line = ""
        for c in 0...0x7F {
            line += make(String(repeating: sc(c), count: length)) is NSMutableString ? "1" : "0"
        }
        rows.append(line)
    }
    r.record("rows", rows)
}
