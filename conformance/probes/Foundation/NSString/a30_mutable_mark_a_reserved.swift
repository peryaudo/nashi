// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a30_mutable_mark_a_reserved(_ r: Recorder) {
    // A30: the String is built at run time from scalars; never a literal typed as NSString.
    func make(_ scalars: [UInt32], reserve: Int = 0) -> String {
        var s = String()
        if reserve > 0 { s.reserveCapacity(reserve) }
        for u in scalars { s.unicodeScalars.append(Unicode.Scalar(u)!) }
        return s
    }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    // [utf16 count, utf8 count, length, code units, is NSMutableString]
    func row(_ s: String, _ x: NSString) -> [Any] { [s.utf16.count, s.utf8.count, x.length, units(x), x is NSMutableString] }
    let plain = make([0xFEFF, 0x61])
    let reserved = make([0xFEFF, 0x61], reserve: 64)
    do { let s = plain; r.record("plain", row(s, NSMutableString(string: s))) }
    do { let s = reserved; r.record("reserved", row(s, NSMutableString(string: s))) }
}
