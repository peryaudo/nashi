// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumSignificantDigits_above_maximum_seven(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    f.minimumSignificantDigits = 7
    r.record("minimum", f.minimumSignificantDigits)
    r.record("maximum", f.maximumSignificantDigits)
    r.record("string", f.string(from: 3.14159))
}
