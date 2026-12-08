// SPDX-License-Identifier: Apache-2.0
// B4: one Data of 5 bytes bridged twice: the same object or two.
import Foundation
import ProbeKit

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b4_same_value_twice_5(_ r: Recorder) {
    let v = Data(seq(5))
    let a = v as NSData
    let b = v as NSData
    r.record("identical", a === b)
}
