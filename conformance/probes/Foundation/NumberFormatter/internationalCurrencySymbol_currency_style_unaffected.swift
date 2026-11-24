// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_internationalCurrencySymbol_currency_style_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.internationalCurrencySymbol = "XTS"
    r.record("currencyCode", f.currencyCode)
    r.record("string", f.string(from: 12.5))
}
