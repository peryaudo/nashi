// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c11_equality_operator_pairs(_ r: Recorder) {
    let a0 = NSNumber(value: Int(1))
    let b0 = NSNumber(value: Double(1.0))
    r.record("int1Double1", [a0 == b0, a0 != b0, a0.isEqual(b0)])
    let a1 = NSNumber(value: Int(1))
    let b1 = NSNumber(value: Int(2))
    r.record("int1Int2", [a1 == b1, a1 != b1, a1.isEqual(b1)])
    let a2 = NSNumber(value: true)
    let b2 = NSNumber(value: Int(1))
    r.record("trueInt1", [a2 == b2, a2 != b2, a2.isEqual(b2)])
    let a3 = NSNumber(value: Float(0.1))
    let b3 = NSNumber(value: Double(0.1))
    r.record("float0_1Double0_1", [a3 == b3, a3 != b3, a3.isEqual(b3)])
}
