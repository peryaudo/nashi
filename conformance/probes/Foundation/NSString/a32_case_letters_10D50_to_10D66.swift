// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a32_case_letters_10D50_to_10D66(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // For every scalar c from U+10D50 to U+10D66 (the last one is the edge, unassigned for the standard library):
    // [c, lowercased(c), uppercased(c), capitalized(c), capitalized(c c),
    //  uppercased(lowercased(c)), lowercased(uppercased(c)), rangeOfCharacter(from: .letters) of c]
    var rows: [[Any]] = []
    for c in UInt32(0x10D50)...UInt32(0x10D66) {
        let x = fromu(units16(c))
        let lower = x.lowercased
        let upper = x.uppercased
        rows.append([
            Int(c), u16(lower), u16(upper), u16(x.capitalized),
            u16(fromu(units16(c) + units16(c)).capitalized),
            u16(fromu(Array(lower.utf16)).uppercased), u16(fromu(Array(upper.utf16)).lowercased),
            rng(x.rangeOfCharacter(from: .letters)),
        ])
    }
    r.record("rows", rows)
}
