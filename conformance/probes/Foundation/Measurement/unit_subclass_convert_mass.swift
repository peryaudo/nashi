// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class Stone: UnitMass, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_subclass_convert_mass(_ r: Recorder) {
    let stone = Stone(symbol: "st", converter: UnitConverterLinear(coefficient: 6350.29318))
    let grams = Measurement(value: 2, unit: stone).converted(to: UnitMass.grams)
    r.record("grams", grams.value)
    r.record("isMass", stone is UnitMass)
}
