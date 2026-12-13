// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_significant_decimal_de_DE_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.usesSignificantDigits = true
    f.maximumSignificantDigits = 4
    f.usesGroupingSeparator = false
    r.record("strings", [1234567.0, 0.0123456, -98.7654].map { f.string(from: NSNumber(value: $0)) })
}
