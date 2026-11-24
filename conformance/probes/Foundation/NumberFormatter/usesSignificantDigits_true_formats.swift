// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_true_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    r.record("strings", [12345678.0, 1234.5678, 100.2345678, 1.23, 0.00000123].map { f.string(from: NSNumber(value: $0)) })
}
