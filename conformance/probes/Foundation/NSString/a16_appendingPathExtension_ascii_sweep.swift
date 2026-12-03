// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a16_appendingPathExtension_ascii_sweep(_ r: Recorder) {
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var isNil: [Bool] = []
    for c in 0x20...0x7E {
        isNil.append(("a" as NSString).appendingPathExtension("t" + sc(c) + "x") == nil)
    }
    r.record("nil", isNil)
}
