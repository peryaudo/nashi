// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_zeroSymbol_currency_de_DE_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.zeroSymbol = "gratis"
    r.record("zero", f.string(from: 0))
    r.record("tiny", f.string(from: 0.001))
    r.record("parsed", f.number(from: "gratis")?.doubleValue)
}
