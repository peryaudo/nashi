// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_to_base_twin(_ r: Recorder) {
    r.record("feet", bits(UnitLength.feet.converter.baseUnitValue(fromValue: 7)))
    r.record("celsius", bits(UnitTemperature.celsius.converter.baseUnitValue(fromValue: -12.5)))
    r.record("negativeZero", bits(UnitMass.grams.converter.baseUnitValue(fromValue: -0.0)))
    r.record("infinity", bits(UnitTemperature.fahrenheit.converter.baseUnitValue(fromValue: -.infinity)))
    r.record("fused", bits(UnitConverterLinear(coefficient: 1.0 / 5.0, constant: -1).baseUnitValue(fromValue: 5)))
}
