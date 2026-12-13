// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_from_base_division(_ r: Recorder) {
    r.record("ten", bits(UnitConverterLinear(coefficient: 10).value(fromBaseUnitValue: 7)))
    r.record("three", bits(UnitConverterLinear(coefficient: 3).value(fromBaseUnitValue: 7)))
}
