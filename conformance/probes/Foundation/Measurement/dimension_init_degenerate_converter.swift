// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_dimension_init_degenerate_converter(_ r: Recorder) {
    let cases: [(String, Double)] = [("zero", 0), ("negative", -1), ("infinite", .infinity), ("nan", .nan)]
    for (name, coefficient) in cases {
        let unit = UnitLength(symbol: name, converter: UnitConverterLinear(coefficient: coefficient))
        let into = Measurement(value: 1, unit: UnitLength.meters).converted(to: unit).value
        let out = Measurement(value: 1, unit: unit).converted(to: UnitLength.meters).value
        r.record(name + ".into", bits(into))
        r.record(name + ".out", bits(out))
    }
}
