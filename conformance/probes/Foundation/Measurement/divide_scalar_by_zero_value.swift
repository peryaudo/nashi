// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_scalar_by_zero_value(_ r: Recorder) {
    let infinite = 1 / Measurement(value: 0, unit: UnitMass.grams)
    let undefined = 0 / Measurement(value: 0, unit: UnitMass.grams)
    r.record("infinite", infinite.value)
    r.record("isNaN", undefined.value.isNaN)
}
