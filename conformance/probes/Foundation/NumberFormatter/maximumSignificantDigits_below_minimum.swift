// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_below_minimum(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 5
    f.maximumSignificantDigits = 2
    r.record("minimum", f.minimumSignificantDigits)
    r.record("maximum", f.maximumSignificantDigits)
    r.record("string", f.string(from: 1.23456789))
}
