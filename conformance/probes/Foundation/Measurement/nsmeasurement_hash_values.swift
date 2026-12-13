// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's raw hash of signed whole, fractional and mixed amounts, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_values(_ r: Recorder) {
    let unit = UnitLength.meters
    let amounts: [(String, Double)] = [
        ("zero", 0.0), ("one", 1.0), ("half", 0.5), ("oneAndHalf", 1.5),
        ("two", 2.0), ("quarter", 0.25), ("twoAndQuarter", 2.25),
        ("tenth", 0.1), ("million", 1000000.0), ("millionAndHalf", 1000000.5),
    ]
    for (label, amount) in amounts {
        r.record(label + ".positive", String(NSMeasurement(doubleValue: amount, unit: unit).hash))
        r.record(label + ".negative", String(NSMeasurement(doubleValue: -amount, unit: unit).hash))
    }
}
