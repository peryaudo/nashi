// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a16_appendingPathExtension_ascii_sweep_b_h(_ r: Recorder) {
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var isNil: [Bool] = []
    for c in 0x20...0x7E {
        isNil.append(("b" as NSString).appendingPathExtension("q" + sc(c) + "z") == nil)
    }
    r.record("nil", isNil)
}
