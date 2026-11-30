// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_bool_vs_others(_ r: Recorder) {
    let a0 = NSNumber(value: true)
    let b0 = NSNumber(value: Int(1))
    r.record("trueInt1", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: true)
    let b1 = NSNumber(value: Int(2))
    r.record("trueInt2", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: true)
    let b2 = NSNumber(value: Double(1.0))
    r.record("trueDouble1", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
    let a3 = NSNumber(value: true)
    let b3 = NSNumber(value: Double(0.5))
    r.record("trueDouble0_5", [a3.isEqual(to: b3), b3.isEqual(to: a3)])
    let a4 = NSNumber(value: false)
    let b4 = NSNumber(value: Int(0))
    r.record("falseInt0", [a4.isEqual(to: b4), b4.isEqual(to: a4)])
    let a5 = NSNumber(value: false)
    let b5 = NSNumber(value: Double(-0.0))
    r.record("falseDoubleMinus0", [a5.isEqual(to: b5), b5.isEqual(to: a5)])
}
