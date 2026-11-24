// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_ignores_fraction_digits_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.usesSignificantDigits = true
    r.record("string", f.string(from: 1234.5))
    r.record("small", f.string(from: 0.5))
}
