// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_changes_symbol(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencyCode = "EUR"
    r.record("currencySymbol", f.currencySymbol)
    r.record("internationalCurrencySymbol", f.internationalCurrencySymbol)
    r.record("string", f.string(from: 1234.5))
}
