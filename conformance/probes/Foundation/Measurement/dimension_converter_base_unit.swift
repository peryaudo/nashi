// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_dimension_converter_base_unit(_ r: Recorder) {
    let converter = UnitLength.meters.converter
    let inputs: [(String, Double)] = [("negativeZero", -0.0), ("nan", .nan), ("infinity", .infinity), ("tiny", 5e-324)]
    for (name, x) in inputs {
        r.record(name + ".toBase", bits(converter.baseUnitValue(fromValue: x)))
        r.record(name + ".fromBase", bits(converter.value(fromBaseUnitValue: x)))
    }
}
