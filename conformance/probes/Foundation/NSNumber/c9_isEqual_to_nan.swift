// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_nan(_ r: Recorder) {
    let a0 = NSNumber(value: Double.nan)
    let b0 = NSNumber(value: Double(1.0))
    r.record("nanDouble1", [a0.isEqual(to: b0), b0.isEqual(to: a0)])
    let a1 = NSNumber(value: Double.nan)
    let b1 = NSNumber(value: Int(1))
    r.record("nanInt1", [a1.isEqual(to: b1), b1.isEqual(to: a1)])
    let a2 = NSNumber(value: Double.nan)
    let b2 = NSNumber(value: Double.infinity)
    r.record("nanInfinity", [a2.isEqual(to: b2), b2.isEqual(to: a2)])
    let nan = NSNumber(value: Double.nan)
    let other = NSNumber(value: Double.nan)
    r.record("nanOther", nan.isEqual(to: other))
    r.record("nanItself", nan.isEqual(to: nan))
}
