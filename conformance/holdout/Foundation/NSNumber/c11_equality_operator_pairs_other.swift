// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c11_equality_operator_pairs_other(_ r: Recorder) {
    let a0 = NSNumber(value: Int(0))
    let b0 = NSNumber(value: false)
    r.record("int0False", [a0 == b0, a0 != b0, a0.isEqual(b0)])
    let a1 = NSNumber(value: Double(2))
    let b1 = NSNumber(value: UInt16(2))
    r.record("double2UInt16_2", [a1 == b1, a1 != b1, a1.isEqual(b1)])
}
