// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_generatesDecimalNumbers_currency_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currency
    f.generatesDecimalNumbers = true
    let n = f.number(from: "1\u{202F}234,56\u{00A0}\u{20AC}")
    r.record("isDecimal", n is NSDecimalNumber)
    r.record("text", n?.stringValue)
}
