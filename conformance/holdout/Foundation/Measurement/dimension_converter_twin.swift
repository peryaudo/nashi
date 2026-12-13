// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_dimension_converter_twin(_ r: Recorder) {
    let linear = UnitMass.ounces.converter as? UnitConverterLinear
    r.record("coefficientBits", linear.map { bits($0.coefficient) })
    r.record("constantBits", linear.map { bits($0.constant) })
    let base = UnitDuration.seconds.converter
    for (name, x) in [("negativeZero", -0.0), ("negativeInfinity", -Double.infinity)] {
        r.record(name + ".toBase", bits(base.baseUnitValue(fromValue: x)))
        r.record(name + ".fromBase", bits(base.value(fromBaseUnitValue: x)))
    }
}
