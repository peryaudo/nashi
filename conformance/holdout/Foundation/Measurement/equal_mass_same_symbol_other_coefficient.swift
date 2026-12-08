// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_mass_same_symbol_other_coefficient(_ r: Recorder) {
    let a = UnitMass(symbol: "stack", converter: UnitConverterLinear(coefficient: 5))
    let b = UnitMass(symbol: "stack", converter: UnitConverterLinear(coefficient: 7))
    r.record("different", a.isEqual(b))
    r.record("same", a.isEqual(UnitMass(symbol: "stack", converter: UnitConverterLinear(coefficient: 5))))
}
