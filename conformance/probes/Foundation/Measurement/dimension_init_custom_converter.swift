// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class SquareConverter: UnitConverter, @unchecked Sendable {
    override func baseUnitValue(fromValue value: Double) -> Double { value * value }
    override func value(fromBaseUnitValue baseUnitValue: Double) -> Double { baseUnitValue.squareRoot() }
}

func probe_Foundation_Measurement_dimension_init_custom_converter(_ r: Recorder) {
    let unit = UnitLength(symbol: "sq", converter: SquareConverter())
    r.record("meters", Measurement(value: 3, unit: unit).converted(to: UnitLength.meters).value)
    r.record("back", Measurement(value: 16, unit: UnitLength.meters).converted(to: unit).value)
}
