// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's hash of subnormal and smallest normal amounts, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_subnormal(_ r: Recorder) {
    let unit = UnitLength.meters
    let pairs: [(String, Double, Double)] = [
        ("zero", Double.leastNonzeroMagnitude, 0.0),
        ("opposite", Double.leastNonzeroMagnitude, -Double.leastNonzeroMagnitude),
        ("twice", Double.leastNonzeroMagnitude, 2.0 * Double.leastNonzeroMagnitude),
        ("normal", Double.leastNonzeroMagnitude, Double.leastNormalMagnitude),
        ("normalOpposite", Double.leastNormalMagnitude, -Double.leastNormalMagnitude),
    ]
    for (label, leftValue, rightValue) in pairs {
        let left = NSMeasurement(doubleValue: leftValue, unit: unit)
        let right = NSMeasurement(doubleValue: rightValue, unit: unit)
        r.record(label + ".equal", left.isEqual(right))
        r.record(label + ".sameHash", left.hash == right.hash)
    }
}
