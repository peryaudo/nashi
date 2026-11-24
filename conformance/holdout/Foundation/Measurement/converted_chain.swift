// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_chain(_ r: Recorder) {
    let stones = UnitMass(symbol: "rock", converter: UnitConverterLinear(coefficient: 6.25))
    let grams = Measurement(value: 4, unit: stones).converted(to: .kilograms).converted(to: .grams)
    let same = Measurement(value: 0.3, unit: stones).converted(to: stones)
    r.record("grams", grams.value)
    r.record("gramSymbol", grams.unit.symbol)
    r.record("sameUnchanged", same.value == 0.3)
}
