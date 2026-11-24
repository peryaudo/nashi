// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencySymbol_leaves_currency_code(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencySymbol = "\u{20AC}"
    r.record("currencyCode", f.currencyCode)
    r.record("internationalCurrencySymbol", f.internationalCurrencySymbol)
}
