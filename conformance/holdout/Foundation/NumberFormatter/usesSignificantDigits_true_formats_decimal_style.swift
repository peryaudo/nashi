// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesSignificantDigits_true_formats_decimal_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesSignificantDigits = true
    r.record("strings", [98765432.0, 0.000456789, -12.000001, 5.0].map { f.string(from: NSNumber(value: $0)) })
}
