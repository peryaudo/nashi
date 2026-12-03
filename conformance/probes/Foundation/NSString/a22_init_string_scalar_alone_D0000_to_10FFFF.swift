// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a22_init_string_scalar_alone_D0000_to_10FFFF(_ r: Recorder) {
    func make(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    // The scalars from U+D0000 to U+10FFFF whose text alone (two code units) makes no
    // NSMutableString, and the count of those that make one.
    var shortScalars: [Int] = []
    var count = 0
    for c in 0xD0000...0x10FFFF {
        if make(sc(c)) is NSMutableString { count += 1 } else { shortScalars.append(c) }
    }
    r.record("short_scalars", shortScalars)
    r.record("mutable_count", count)
}
