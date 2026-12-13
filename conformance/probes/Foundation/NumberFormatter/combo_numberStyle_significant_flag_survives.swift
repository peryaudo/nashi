// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_numberStyle_significant_flag_survives(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    f.numberStyle = .percent
    r.record("uses", f.usesSignificantDigits)
    r.record("string", f.string(from: 0.12345))
}
