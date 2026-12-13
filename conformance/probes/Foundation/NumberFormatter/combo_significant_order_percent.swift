// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_significant_order_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 3
    f.minimumSignificantDigits = 5
    r.record("digits", [f.minimumSignificantDigits, f.maximumSignificantDigits])
    r.record("string", f.string(from: 0.123456))
}
