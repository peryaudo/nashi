// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_false_again(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.usesSignificantDigits = false
    r.record("readBack", f.usesSignificantDigits)
    r.record("strings", [1234.5678, 0.00000123].map { f.string(from: NSNumber(value: $0)) })
}
