// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_hash_set_mixed_mass(_ r: Recorder) {
    let masses: Set = [
        Measurement(value: 2, unit: UnitMass.kilograms),
        Measurement(value: 2000, unit: UnitMass.grams),
        Measurement(value: 2, unit: UnitMass.grams),
    ]
    let kilograms = Measurement(value: 2, unit: UnitMass.kilograms)
    let grams = Measurement(value: 2000, unit: UnitMass.grams)
    r.record("count", masses.count)
    r.record("sameHash", kilograms.hashValue == grams.hashValue)
}
