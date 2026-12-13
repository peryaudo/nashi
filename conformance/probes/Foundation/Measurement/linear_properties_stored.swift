// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_properties_stored(_ r: Recorder) {
    let inputs: [(String, Double)] = [("zero", 0), ("negativeZero", -0.0), ("negative", -2.5), ("infinity", .infinity), ("nan", .nan), ("tiny", .leastNonzeroMagnitude)]
    for (name, x) in inputs {
        let converter = UnitConverterLinear(coefficient: x, constant: x)
        r.record(name + ".coefficient", bits(converter.coefficient))
        r.record(name + ".constant", bits(converter.constant))
    }
}
