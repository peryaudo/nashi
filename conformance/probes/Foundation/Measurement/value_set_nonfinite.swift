// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_value_set_nonfinite(_ r: Recorder) {
    var mass = Measurement(value: 1, unit: UnitMass.kilograms)
    mass.value = Double.infinity
    r.record("infinite", mass.value)
    mass.value = Double.nan
    r.record("isNaN", mass.value.isNaN)
}
