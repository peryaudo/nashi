// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_sorted_mass(_ r: Recorder) {
    let masses = [
        Measurement(value: 1, unit: UnitMass.kilograms),
        Measurement(value: 1, unit: UnitMass.pounds),
        Measurement(value: 750, unit: UnitMass.grams),
    ]
    let sorted = masses.sorted()
    r.record("symbols", sorted.map { $0.unit.symbol })
    r.record("largest", masses.max()?.unit.symbol)
}
