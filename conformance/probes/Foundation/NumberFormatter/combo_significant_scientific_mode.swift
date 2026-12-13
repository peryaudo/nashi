// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_significant_scientific_mode(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    f.roundingMode = .up
    r.record("strings", [12345.0, 0.00123].map { f.string(from: NSNumber(value: $0)) })
}
