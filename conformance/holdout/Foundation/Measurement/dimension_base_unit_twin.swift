// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Tick: Dimension, @unchecked Sendable {
    static let base = Tick(symbol: "tk", converter: UnitConverterLinear(coefficient: 1))
    override class func baseUnit() -> Self { base as! Self }
}

func probe_Foundation_Measurement_dimension_base_unit_twin(_ r: Recorder) {
    r.record("mass", UnitMass.baseUnit() === UnitMass.kilograms)
    r.record("repeated", UnitTemperature.baseUnit() === UnitTemperature.baseUnit())
    let ten = Tick(symbol: "t10", converter: UnitConverterLinear(coefficient: 10))
    let four = Tick(symbol: "t4", converter: UnitConverterLinear(coefficient: 4))
    let difference = Measurement(value: 3, unit: ten) - Measurement(value: 2, unit: four)
    r.record("symbol", difference.unit.symbol)
    r.record("value", difference.value)
}
