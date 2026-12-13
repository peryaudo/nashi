// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_to_base_linear(_ r: Recorder) {
    r.record("kilometers", bits(UnitLength.kilometers.converter.baseUnitValue(fromValue: 1.5)))
    r.record("fahrenheit", bits(UnitTemperature.fahrenheit.converter.baseUnitValue(fromValue: 32)))
}
