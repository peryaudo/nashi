// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_set_formats_two(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    r.record("readBack", f.maximumSignificantDigits)
    r.record("strings", [98765.0, 0.04567, 3.14159, -101.0].map { f.string(from: NSNumber(value: $0)) })
}
