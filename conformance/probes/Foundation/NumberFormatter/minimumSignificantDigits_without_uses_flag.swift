// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumSignificantDigits_without_uses_flag(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumSignificantDigits = 5
    f.usesSignificantDigits = false
    r.record("readBack", f.minimumSignificantDigits)
    r.record("string", f.string(from: 1.5))
}
