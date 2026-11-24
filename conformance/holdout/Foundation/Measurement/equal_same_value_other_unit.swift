// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_same_value_other_unit(_ r: Recorder) {
    let grams = Measurement(value: 1, unit: UnitMass.grams)
    let kilograms = Measurement(value: 1, unit: UnitMass.kilograms)
    let duration = Measurement(value: 1, unit: UnitDuration.seconds)
    r.record("sameDimension", grams == kilograms)
    r.record("otherDimension", grams == duration)
}
