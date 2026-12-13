// SPDX-License-Identifier: Apache-2.0
// Whether NSMeasurement's hash depends on an ordinary finite amount, the unit being one object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_amounts(_ r: Recorder) {
    let unit = UnitLength.meters
    let pairs: [(String, Double, Double)] = [
        ("same", 1.0, 1.0),
        ("oneTwo", 1.0, 2.0),
        ("fraction", 1.0, 1.5),
        ("opposite", 3.0, -3.0),
        ("far", 7.0, 1000000.0),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
