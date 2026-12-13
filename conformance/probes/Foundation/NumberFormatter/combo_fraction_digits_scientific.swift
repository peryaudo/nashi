// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_fraction_digits_scientific(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    f.maximumFractionDigits = 1
    f.minimumFractionDigits = 3
    r.record("digits", [f.minimumFractionDigits, f.maximumFractionDigits])
    r.record("string", f.string(from: 31415.9))
}
