// SPDX-License-Identifier: Apache-2.0
// B3: a var Data of 5 bytes bridged to NSData, then the value changed: the object's first bytes and length.
import Foundation
import ProbeKit

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b3_data_to_nsdata_then_changed_5(_ r: Recorder) {
    var v = Data(seq(5))
    let o = v as NSData
    v[0] = 0x77
    v.append(9)
    r.record("first", Int(o[0]))
    r.record("length", o.length)
}
