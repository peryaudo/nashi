// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_currency_keyword(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US@currency=EUR")
    f.numberStyle = .currency
    r.record("currencyCode", f.currencyCode)
    r.record("string", f.string(from: 12.5))
}
