// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_to_base_nonfinite(_ r: Recorder) {
    let inputs: [(String, Double)] = [("infinity", .infinity), ("negativeInfinity", -.infinity), ("nan", .nan), ("negativeZero", -0.0)]
    for (name, x) in inputs {
        r.record(name + ".kilometers", bits(UnitLength.kilometers.converter.baseUnitValue(fromValue: x)))
        r.record(name + ".celsius", bits(UnitTemperature.celsius.converter.baseUnitValue(fromValue: x)))
    }
}
