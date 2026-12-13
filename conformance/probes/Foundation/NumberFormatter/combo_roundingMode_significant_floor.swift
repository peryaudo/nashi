// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingMode_significant_floor(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 2
    f.roundingMode = .floor
    r.record("strings", [1.99, -1.99, 199.0].map { f.string(from: NSNumber(value: $0)) })
}
