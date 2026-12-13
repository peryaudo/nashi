// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_fraction_digits_max_below_min_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .percent
    f.minimumFractionDigits = 4
    f.maximumFractionDigits = 2
    r.record("digits", [f.minimumFractionDigits, f.maximumFractionDigits])
    r.record("string", f.string(from: 0.123456))
}
