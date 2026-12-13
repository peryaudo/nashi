// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_dimension_init_converter_identity(_ r: Recorder) {
    let converter = UnitConverterLinear(coefficient: 2.5, constant: 1)
    let unit = Dimension(symbol: "dd", converter: converter)
    r.record("identical", unit.converter === converter)
    r.record("isEqual", unit.converter.isEqual(converter))
    r.record("symbol", unit.symbol)
}
