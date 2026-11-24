// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_change_updates_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    let dollars = f.currencyCode
    f.locale = Locale(identifier: "ja_JP")
    r.record("codes", [dollars, f.currencyCode])
    r.record("string", f.string(from: 1234.5))
}
