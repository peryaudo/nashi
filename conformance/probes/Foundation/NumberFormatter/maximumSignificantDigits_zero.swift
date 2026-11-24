// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 3
    f.maximumSignificantDigits = 0
    r.record("readBack", f.maximumSignificantDigits)
    r.record("string", f.string(from: 123.456))
}
