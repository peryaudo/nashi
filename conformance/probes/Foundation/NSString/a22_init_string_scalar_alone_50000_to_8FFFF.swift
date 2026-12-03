// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_init_string_scalar_alone_50000_to_8FFFF(_ r: Recorder) {
    func make(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    // The scalars from U+50000 to U+8FFFF whose text alone (two code units) makes no
    // NSMutableString, and the count of those that make one.
    var shortScalars: [Int] = []
    var count = 0
    for c in 0x50000...0x8FFFF {
        if make(sc(c)) is NSMutableString { count += 1 } else { shortScalars.append(c) }
    }
    r.record("short_scalars", shortScalars)
    r.record("mutable_count", count)
}
