// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Beat: Dimension, @unchecked Sendable {
    static let base = Beat(symbol: "b", converter: UnitConverterLinear(coefficient: 1))
    override class func baseUnit() -> Self { base as! Self }
}

func probe_Foundation_Measurement_dimension_base_unit_override(_ r: Recorder) {
    let double = Beat(symbol: "x2", converter: UnitConverterLinear(coefficient: 2))
    let triple = Beat(symbol: "x3", converter: UnitConverterLinear(coefficient: 3))
    let sum = Measurement(value: 5, unit: double) + Measurement(value: 7, unit: triple)
    r.record("symbol", sum.unit.symbol)
    r.record("value", sum.value)
    let difference = Measurement(value: 9, unit: triple) - Measurement(value: 4, unit: double)
    r.record("differenceSymbol", difference.unit.symbol)
    r.record("differenceValue", difference.value)
}
