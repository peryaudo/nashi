// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesSignificantDigits_percent_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.usesSignificantDigits = true
    r.record("strings", [0.123456, 0.0005, 2.5].map { f.string(from: NSNumber(value: $0)) })
}
