// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesSignificantDigits_currency_min_max(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 2
    f.maximumSignificantDigits = 4
    r.record("strings", [5.0, 1234.5678, 0.00123].map { f.string(from: NSNumber(value: $0)) })
}
