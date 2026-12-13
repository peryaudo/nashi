// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_integer_digits_max_below_min_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.minimumIntegerDigits = 4
    f.maximumIntegerDigits = 2
    r.record("digits", [f.minimumIntegerDigits, f.maximumIntegerDigits])
    r.record("string", f.string(from: 987.65))
}
