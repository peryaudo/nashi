// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_length_same_symbol_other_coefficient(_ r: Recorder) {
    let a = UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2))
    let b = UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.3))
    let c = UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2))
    r.record("differentCoefficient", a.isEqual(b))
    r.record("sameCoefficient", a.isEqual(c))
    r.record("differentConstant", a.isEqual(UnitLength(symbol: "span", converter: UnitConverterLinear(coefficient: 0.2, constant: 1))))
    r.record("differentSymbol", a.isEqual(UnitLength(symbol: "hand", converter: UnitConverterLinear(coefficient: 0.2))))
    r.record("measurementsEqual", Measurement(value: 1, unit: a) == Measurement(value: 1, unit: b))
}
