// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_integer_digits_max_percent_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.maximumIntegerDigits = 1
    r.record("string", f.string(from: 3.45))
    r.record("parsed", f.number(from: "345%")?.doubleValue)
}
