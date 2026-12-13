// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesSignificantDigits_off_restores_fraction(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    r.record("on", f.string(from: 1234.5678))
    f.usesSignificantDigits = false
    r.record("off", f.string(from: 1234.5678))
}
