// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_currencyCode_chf_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.currencyCode = "CHF"
    r.record("symbol", f.currencySymbol)
    r.record("international", f.internationalCurrencySymbol)
    r.record("string", f.string(from: 1234.56))
}
