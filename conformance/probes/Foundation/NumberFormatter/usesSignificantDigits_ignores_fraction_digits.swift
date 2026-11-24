// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_ignores_fraction_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 4
    f.maximumFractionDigits = 4
    f.minimumIntegerDigits = 6
    f.usesSignificantDigits = true
    r.record("string", f.string(from: 12.5))
    r.record("minimumFractionDigits", f.minimumFractionDigits)
}
