// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class Rankine: UnitTemperature, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_subclass_convert_temperature(_ r: Recorder) {
    let ra = Rankine(symbol: "R", converter: UnitConverterLinear(coefficient: 5.0 / 9.0))
    let k = Measurement(value: 900, unit: ra).converted(to: UnitTemperature.kelvin)
    r.record("kelvin", k.value)
    r.record("isTemperature", ra is UnitTemperature)
}
