// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_set_by_limits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumSignificantDigits = 3
    r.record("afterMaximum", f.usesSignificantDigits)
    let g = NumberFormatter()
    g.minimumSignificantDigits = 2
    r.record("afterMinimum", g.usesSignificantDigits)
}
