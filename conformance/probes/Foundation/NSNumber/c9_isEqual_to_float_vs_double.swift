// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_float_vs_double(_ r: Recorder) {
    let a0 = NSNumber(value: Float(0.1))
    let b0 = NSNumber(value: Double(0.1))
    r.record("float_vs_double_0_1", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: Float(0.5))
    let b1 = NSNumber(value: Double(0.5))
    r.record("float_vs_double_0_5", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: Float(16_777_216))
    let b2 = NSNumber(value: Int32(16_777_217))
    r.record("float_two_pow24_vs_int32", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
}
