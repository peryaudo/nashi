// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a34_age17_case_word_16EA0_h(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    // Several scalars of age 17.0 in one word: U+16EBB U+16EA0 U+A7CF U+16ED3 U+A7CE.
    let x = fromu([UInt32(0x16EBB), 0x16EA0, 0xA7CF, 0x16ED3, 0xA7CE].flatMap(units16))
    let lower = x.lowercased
    let upper = x.uppercased
    r.record("lowercased", u16(lower))
    r.record("uppercased", u16(upper))
    r.record("capitalized", u16(x.capitalized))
    r.record("compare_lower", x.compare(lower, options: .caseInsensitive).rawValue)
    r.record("compare_upper", x.compare(upper, options: .caseInsensitive).rawValue)
}
