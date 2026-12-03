// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_copy_basic_plane_last_lengths_11_to_12(_ r: Recorder) {
    func make(_ s: String) -> NSString { NSMutableString(string: s).copy() as! NSString }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    // For each length L: the code units c from U+0080 to U+FFFF (surrogates left out) for
    // which L - 1 copies of "a" followed by c make no NSMutableString, and the count of those
    // that make one.
    var shortUnits: [[Int]] = []
    var mutableCounts: [Int] = []
    for length in 11...12 {
        let prefix = String(repeating: "a", count: length - 1)
        var units: [Int] = []
        var count = 0
        for c in 0x80...0xFFFF where !(0xD800...0xDFFF).contains(c) {
            if make(prefix + sc(c)) is NSMutableString { count += 1 } else { units.append(c) }
        }
        shortUnits.append(units)
        mutableCounts.append(count)
    }
    r.record("lengths", Array(11...12))
    r.record("short_units", shortUnits)
    r.record("mutable_counts", mutableCounts)
}
