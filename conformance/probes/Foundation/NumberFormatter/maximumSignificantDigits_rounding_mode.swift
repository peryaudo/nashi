// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_rounding_mode(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    f.roundingMode = .down
    let down = f.string(from: 1299)
    f.roundingMode = .up
    let up = f.string(from: 1201)
    r.record("strings", [down, up])
}
