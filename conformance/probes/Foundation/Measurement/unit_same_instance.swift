// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_same_instance(_ r: Recorder) {
    let unit = UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2286))
    let length = Measurement(value: 1, unit: unit)
    r.record("identical", length.unit === unit)
}
