// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_converter_from_base_linear(_ r: Recorder) {
    r.record("kilometers", bits(UnitLength.kilometers.converter.value(fromBaseUnitValue: 1500)))
    r.record("fahrenheit", bits(UnitTemperature.fahrenheit.converter.value(fromBaseUnitValue: 273.15)))
}
