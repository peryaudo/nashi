// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_symbol_text_twin(_ r: Recorder) {
    let unit: Unit = UnitDuration(symbol: "fortnight", converter: UnitConverterLinear(coefficient: 1_209_600))
    r.record("plain", Unit(symbol: "goals").symbol)
    r.record("dimension", unit.symbol)
    let inputs = [" ", "\u{2126}", "o\u{308}"]
    for (index, text) in inputs.enumerated() {
        r.record("scalars\(index)", Unit(symbol: text).symbol.unicodeScalars.map { Int($0.value) })
    }
}
