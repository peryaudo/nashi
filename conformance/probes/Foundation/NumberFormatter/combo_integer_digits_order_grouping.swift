// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_integer_digits_order_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.maximumIntegerDigits = 2
    f.minimumIntegerDigits = 5
    r.record("digits", [f.minimumIntegerDigits, f.maximumIntegerDigits])
    r.record("string", f.string(from: 123456.5))
}
