// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_copy_ascii_one_unit_sweep(_ r: Recorder) {
    func make(_ s: String) -> NSString { NSMutableString(string: s).copy() as! NSString }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    // rows[L - 1][p]: the character at index c of the line is "1" when the text of L units,
    // all "a" but the code unit c (U+0000 to U+007F) at index p, is an NSMutableString.
    var rows: [[String]] = []
    for length in 1...16 {
        var byPosition: [String] = []
        for p in 0..<length {
            var line = ""
            for c in 0...0x7F {
                let s = String(repeating: "a", count: p) + sc(c) + String(repeating: "a", count: length - 1 - p)
                line += make(s) is NSMutableString ? "1" : "0"
            }
            byPosition.append(line)
        }
        rows.append(byPosition)
    }
    r.record("rows", rows)
}
