// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_multiplier_currency_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.multiplier = 1000
    r.record("string", f.string(from: 1.5))
    r.record("number", f.number(from: "2.000,00\u{00A0}\u{20AC}")?.doubleValue)
}
