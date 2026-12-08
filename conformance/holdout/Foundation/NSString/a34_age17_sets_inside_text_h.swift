// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a34_age17_sets_inside_text_h(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // "-", c, "-" for c of age 17.0: a Tolong Siki digit, a Tai Yo letter, a Sidetic letter,
    // a CJK ideograph, the Saudi riyal sign. For each:
    // [c, rangeOfCharacter(from: .letters), (from: .decimalDigits), (from: .whitespaces)]
    var rows: [[Any]] = []
    for c in [UInt32(0x11DE5), 0x1E6C7, 0x10948, 0x33000, 0x20C1] {
        let x = fromu([0x2D] + units16(c) + [0x2D])
        rows.append([Int(c), rng(x.rangeOfCharacter(from: .letters)),
                     rng(x.rangeOfCharacter(from: .decimalDigits)),
                     rng(x.rangeOfCharacter(from: .whitespaces))])
    }
    r.record("rows", rows)
}
