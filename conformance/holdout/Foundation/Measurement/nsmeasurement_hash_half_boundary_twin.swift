// SPDX-License-Identifier: Apache-2.0
// NSMeasurement's raw hash of the Doubles on each side of a half amount, one unit object.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_nsmeasurement_hash_half_boundary_twin(_ r: Recorder) {
    let unit = UnitMass.kilograms
    let halves: [(String, Double)] = [
        ("twoAndHalf", 2.5), ("negativeThreeAndHalf", -3.5), ("large", 4096.5),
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
