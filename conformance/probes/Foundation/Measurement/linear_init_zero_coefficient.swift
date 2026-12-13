// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_init_zero_coefficient(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 0, constant: 5)
    r.record("atConstant", bits(converter.value(fromBaseUnitValue: 5)))
    r.record("above", bits(converter.value(fromBaseUnitValue: 6)))
}
