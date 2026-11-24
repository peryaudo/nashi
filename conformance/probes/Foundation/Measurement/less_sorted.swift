// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_sorted(_ r: Recorder) {
    let lengths = [
        Measurement(value: 1, unit: UnitLength.kilometers),
        Measurement(value: 500, unit: UnitLength.meters),
        Measurement(value: 1, unit: UnitLength.miles),
        Measurement(value: 20, unit: UnitLength.centimeters),
    ]
    let sorted = lengths.sorted()
    r.record("symbols", sorted.map { $0.unit.symbol })
    r.record("values", sorted.map { $0.value })
}
