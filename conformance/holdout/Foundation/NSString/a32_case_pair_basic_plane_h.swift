// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a32_case_pair_basic_plane_h(_ r: Recorder) {
    func units16(_ v: UInt32) -> [UInt16] {
        if v < 0x10000 { return [UInt16(v)] }
        let w = v - 0x10000
        return [UInt16(0xD800 + (w >> 10)), UInt16(0xDC00 + (w & 0x3FF))]
    }
    // The receiver is made from code units, never through a String.
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", x.length] : [false, x.location, x.length] }
    // For each scalar c of the BMP ranges: [c, lowercased(c c), uppercased(c c)]
    var rows: [[Any]] = []
    for c in [UInt32(0x1C89), 0x1C8A, 0xA7CB, 0xA7CC, 0xA7CD, 0xA7DA, 0xA7DB, 0xA7DC] {
        let x = fromu(units16(c) + units16(c))
        rows.append([Int(c), u16(x.lowercased), u16(x.uppercased)])
    }
    r.record("rows", rows)
}
