// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's raw hash of signed whole, fractional and mixed amounts, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_values_twin(_ r: Recorder) {
    let unit = UnitMass.kilograms
    let amounts: [(String, Double)] = [
        ("three", 3.0), ("eighth", 0.125), ("sevenAndThreeQuarters", 7.75),
        ("third", 1.0 / 3.0), ("large", 123456789.0), ("largeAndQuarter", 4096.25),
    ]
    for (label, amount) in amounts {
        r.record(label + ".positive", String(NSMeasurement(doubleValue: amount, unit: unit).hash))
        r.record(label + ".negative", String(NSMeasurement(doubleValue: -amount, unit: unit).hash))
    }
}
