// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_linear_init_coefficient_convert(_ r: Recorder) {
    let quarter = UnitMass(symbol: "qk", converter: UnitConverterLinear(coefficient: 0.25))
    r.record("kilograms", Measurement(value: 4, unit: quarter).converted(to: UnitMass.kilograms).value)
}
