// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a2_ascii_data_using_latin_range(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var isNil: [Bool] = []
    for u in 0x80...0xFF {
        isNil.append(ns(sc(u)).data(using: NSASCIIStringEncoding) == nil)
    }
    r.record("nil", isNil)
}
