// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 4
    r.record("readBack", f.maximumSignificantDigits)
    r.record("strings", [12345.0, 123.456, 100.234, 1.23, 0.00012345].map { f.string(from: NSNumber(value: $0)) })
}
