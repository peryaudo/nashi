// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumSignificantDigits_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.minimumSignificantDigits = -4
    r.record("readBack", f.minimumSignificantDigits)
    r.record("string", f.string(from: 12.5))
}
