// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_symbol_unicode(_ r: Recorder) {
    let inputs = ["", "a b c", "\u{B5}", "\u{3BC}", "e\u{301}"]
    for (index, text) in inputs.enumerated() {
        let symbol = Unit(symbol: text).symbol
        r.record("scalars\(index)", symbol.unicodeScalars.map { Int($0.value) })
    }
}
