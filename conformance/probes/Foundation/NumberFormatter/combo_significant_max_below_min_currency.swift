// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_significant_max_below_min_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 6
    f.maximumSignificantDigits = 2
    r.record("digits", [f.minimumSignificantDigits, f.maximumSignificantDigits])
    r.record("string", f.string(from: 1234.5678))
}
