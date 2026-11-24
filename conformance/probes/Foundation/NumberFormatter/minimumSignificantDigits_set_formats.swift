// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumSignificantDigits_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = 4
    r.record("readBack", f.minimumSignificantDigits)
    r.record("strings", [123.0, 123.45, 1.23, 0.000123, -5.0].map { f.string(from: NSNumber(value: $0)) })
}
