// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a3_macroman_canBeConverted_latin_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var out: [Bool] = []
    for u in 0x80...0xFF {
        out.append(ns(sc(u)).canBeConverted(to: NSMacOSRomanStringEncoding))
    }
    r.record("convertible", out)
}
