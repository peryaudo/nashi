// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_properties_repeated(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 0.1, constant: 0.3)
    r.record("coefficientSame", converter.coefficient.bitPattern == converter.coefficient.bitPattern)
    r.record("constantSame", converter.constant.bitPattern == converter.constant.bitPattern)
    r.record("coefficient", bits(converter.coefficient))
    r.record("constant", bits(converter.constant))
}
