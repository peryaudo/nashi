// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_zeros_infinities(_ r: Recorder) {
    let a0 = NSNumber(value: Double(0.0))
    let b0 = NSNumber(value: Double(-0.0))
    r.record("zeroNegativeZero", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: Double.infinity)
    let b1 = NSNumber(value: Double.greatestFiniteMagnitude)
    r.record("infinityGreatest", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: Double.infinity)
    let b2 = NSNumber(value: Int64.max)
    r.record("infinityInt64Max", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
    let a3 = NSNumber(value: Double.infinity)
    let b3 = NSNumber(value: Double.infinity)
    r.record("infinityInfinity", [a3.isEqual(to: b3), b3.isEqual(to: a3)])
    let a4 = NSNumber(value: -Double.infinity)
    let b4 = NSNumber(value: Int64.min)
    r.record("minusInfinityInt64Min", [a4.isEqual(to: b4), b4.isEqual(to: a4)])
}
