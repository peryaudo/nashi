// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a32_letters_after_digit_supplementary_h(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // For each scalar c of U+10D50 to U+10D65 and U+10D70 to U+10D85: [c, rangeOfCharacter(from: .letters) of "1", c]
    var rows: [[Any]] = []
    for c in Array(UInt32(0x10D50)...UInt32(0x10D65)) + Array(UInt32(0x10D70)...UInt32(0x10D85)) {
        rows.append([Int(c), rng(fromu([0x31] + units16(c)).rangeOfCharacter(from: .letters))])
    }
    r.record("rows", rows)
}
