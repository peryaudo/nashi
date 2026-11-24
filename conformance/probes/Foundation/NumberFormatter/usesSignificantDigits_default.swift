// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("unconfigured", f.usesSignificantDigits)
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("decimal", f.usesSignificantDigits)
    f.numberStyle = .scientific
    r.record("scientific", f.usesSignificantDigits)
}
