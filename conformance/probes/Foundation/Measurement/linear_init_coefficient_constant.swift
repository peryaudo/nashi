// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_init_coefficient_constant(_ r: Recorder) {
    r.record("constant", bits(UnitConverterLinear(coefficient: 2.5).constant))
    r.record("coefficient", bits(UnitConverterLinear(coefficient: 2.5).coefficient))
}
