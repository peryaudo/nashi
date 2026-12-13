// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_change_updates_currency_en_GB_code(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_GB")
    f.numberStyle = .currency
    r.record("code", f.currencyCode)
    r.record("symbol", f.currencySymbol)
    r.record("text", f.string(from: NSNumber(value: 12.5)))
}
