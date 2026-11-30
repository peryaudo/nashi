// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_int_vs_double(_ r: Recorder) {
    let a0 = NSNumber(value: Int(1))
    let b0 = NSNumber(value: Double(1.5))
    r.record("int1_double1_5", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: Int(2))
    let b1 = NSNumber(value: Double(1.5))
    r.record("int2_double1_5", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: Int(1))
    let b2 = NSNumber(value: Double(1.0))
    r.record("int1_double1", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
    let a3 = NSNumber(value: Int(-1))
    let b3 = NSNumber(value: Double(-0.5))
    r.record("intMinus1_doubleMinus0_5", [a3.isEqual(to: b3), b3.isEqual(to: a3)])
}
