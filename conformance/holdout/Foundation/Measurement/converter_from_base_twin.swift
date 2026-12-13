// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_from_base_twin(_ r: Recorder) {
    r.record("feet", bits(UnitLength.feet.converter.value(fromBaseUnitValue: 100)))
    r.record("celsius", bits(UnitTemperature.celsius.converter.value(fromBaseUnitValue: 0)))
    r.record("negativeZero", bits(UnitMass.grams.converter.value(fromBaseUnitValue: -0.0)))
    r.record("infinity", bits(UnitTemperature.fahrenheit.converter.value(fromBaseUnitValue: .infinity)))
    r.record("division", bits(UnitConverterLinear(coefficient: 49).value(fromBaseUnitValue: 1)))
}
