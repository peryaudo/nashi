// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_zero_value(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 3
    r.record("zero", f.string(from: 0))
    r.record("negativeZero", f.string(from: NSNumber(value: -0.0)))
}
