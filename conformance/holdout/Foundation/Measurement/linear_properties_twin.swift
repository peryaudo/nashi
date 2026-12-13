// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_properties_twin(_ r: Recorder) {
    let inputs: [(String, Double)] = [("negativeInfinity", -.infinity), ("huge", .greatestFiniteMagnitude), ("third", 1.0 / 3.0)]
    for (name, x) in inputs {
        let unit = UnitDuration(symbol: name, converter: UnitConverterLinear(coefficient: x, constant: -x))
        let linear = unit.converter as? UnitConverterLinear
        r.record(name + ".coefficient", linear.map { bits($0.coefficient) })
        r.record(name + ".constant", linear.map { bits($0.constant) })
        r.record(name + ".again", linear.map { bits($0.coefficient) })
    }
}
