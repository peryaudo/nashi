// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_change_updates_currency_gb(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currency
    let euros = f.currencyCode
    f.locale = Locale(identifier: "en_GB")
    r.record("codes", [euros, f.currencyCode])
    r.record("string", f.string(from: 99.5))
}
