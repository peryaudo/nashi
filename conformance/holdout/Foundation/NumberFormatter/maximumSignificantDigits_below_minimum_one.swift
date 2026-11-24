// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_below_minimum_one(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 4
    f.maximumSignificantDigits = 1
    r.record("minimum", f.minimumSignificantDigits)
    r.record("maximum", f.maximumSignificantDigits)
    r.record("string", f.string(from: 271.828))
}
