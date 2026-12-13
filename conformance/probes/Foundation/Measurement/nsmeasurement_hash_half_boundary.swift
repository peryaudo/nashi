// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's raw hash of the Doubles on each side of a half amount, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_half_boundary(_ r: Recorder) {
    let unit = UnitLength.meters
    let halves: [(String, Double)] = [
        ("half", 0.5), ("oneAndHalf", 1.5), ("millionAndHalf", 1000000.5),
    ]
    for (label, half) in halves {
        let amounts: [(String, Double)] = [
            ("below", half.nextDown), ("exact", half), ("above", half.nextUp),
        ]
        for (side, amount) in amounts {
            r.record(label + "." + side, String(NSMeasurement(doubleValue: amount, unit: unit).hash))
        }
    }
}
