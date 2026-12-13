// SPDX-License-Identifier: Apache-2.0
// Whether NSMeasurement's hash depends on an ordinary finite amount, the unit being one object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_amounts_twin(_ r: Recorder) {
    let unit = UnitDuration.seconds
    let pairs: [(String, Double, Double)] = [
        ("same", 42.0, 42.0),
        ("neighbours", 10.0, 11.0),
        ("small", 0.25, 0.75),
        ("signs", -8.0, 8.0),
        ("large", 5.0, 123456789.0),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
