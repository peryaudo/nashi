// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_length_mass_same_symbol(_ r: Recorder) {
    let length = UnitLength(symbol: "zz", converter: UnitConverterLinear(coefficient: 2, constant: 0))
    let mass = UnitMass(symbol: "zz", converter: UnitConverterLinear(coefficient: 2, constant: 0))
    r.record("lengthIsEqualMass", length.isEqual(mass))
    r.record("massIsEqualLength", mass.isEqual(length))
    let general = Dimension(symbol: "zz", converter: UnitConverterLinear(coefficient: 2, constant: 0))
    r.record("lengthIsEqualDimension", length.isEqual(general))
    r.record("dimensionIsEqualLength", general.isEqual(length))
    r.record("converterEqual", length.converter.isEqual(mass.converter))
}
