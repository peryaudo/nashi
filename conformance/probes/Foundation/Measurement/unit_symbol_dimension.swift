// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_symbol_dimension(_ r: Recorder) {
    let custom: Unit = UnitLength(symbol: "hand", converter: UnitConverterLinear(coefficient: 0.1016))
    let kilometers: Unit = UnitLength.kilometers
    r.record("custom", custom.symbol)
    r.record("kilometers", kilometers.symbol)
}
