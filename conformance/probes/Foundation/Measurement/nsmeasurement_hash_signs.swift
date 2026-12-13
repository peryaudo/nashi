// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's hash of finite amounts of opposite sign, from fractions to the largest, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_signs(_ r: Recorder) {
    let unit = UnitLength.meters
    let pairs: [(String, Double, Double)] = [
        ("fraction", 1.5, -1.5),
        ("half", 0.5, -0.5),
        ("greatest", Double.greatestFiniteMagnitude, -Double.greatestFiniteMagnitude),
        ("greatestNeighbor", Double.greatestFiniteMagnitude, Double.greatestFiniteMagnitude.nextDown),
        ("greatestZero", Double.greatestFiniteMagnitude, 0.0),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
