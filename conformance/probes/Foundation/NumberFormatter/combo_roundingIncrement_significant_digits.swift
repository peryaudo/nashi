// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingIncrement_significant_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 3
    f.roundingIncrement = 5
    r.record("strings", [12.0, 13.0, 1234.0].map { f.string(from: NSNumber(value: $0)) })
}
