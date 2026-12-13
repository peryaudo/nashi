// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_to_base_fused(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 1.0 / 3.0, constant: -1)
    r.record("result", bits(converter.baseUnitValue(fromValue: 3)))
}
