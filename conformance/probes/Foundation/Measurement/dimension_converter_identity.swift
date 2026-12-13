// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_dimension_converter_identity(_ r: Recorder) {
    let unit = UnitTemperature.celsius
    r.record("predefined", unit.converter === unit.converter)
    let custom = UnitMass(symbol: "q", converter: UnitConverterLinear(coefficient: 3))
    r.record("custom", custom.converter === custom.converter)
}
