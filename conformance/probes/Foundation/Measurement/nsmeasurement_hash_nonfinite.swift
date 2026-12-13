// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's hash of infinite and NaN amounts against zero and each other, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_nonfinite(_ r: Recorder) {
    let unit = UnitLength.meters
    let pairs: [(String, Double, Double)] = [
        ("infinityZero", Double.infinity, 0.0),
        ("negativeInfinityZero", -Double.infinity, 0.0),
        ("nanZero", Double.nan, 0.0),
        ("infinities", Double.infinity, -Double.infinity),
        ("infinityNaN", Double.infinity, Double.nan),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
