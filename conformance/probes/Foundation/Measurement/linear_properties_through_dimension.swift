// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_properties_through_dimension(_ r: Recorder) {
    let unit = UnitMass(symbol: "q", converter: UnitConverterLinear(coefficient: 0.7, constant: -3.25))
    let linear = unit.converter as? UnitConverterLinear
    r.record("coefficient", linear.map { bits($0.coefficient) })
    r.record("constant", linear.map { bits($0.constant) })
}
