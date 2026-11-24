// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumSignificantDigits_set_formats_three(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 3
    r.record("readBack", f.minimumSignificantDigits)
    r.record("strings", [7.0, 0.5, 45678.9, -0.02].map { f.string(from: NSNumber(value: $0)) })
}
