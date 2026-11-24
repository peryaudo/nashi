// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_resets_minimum_fraction_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.minimumFractionDigits = 3
    f.numberStyle = .percent
    r.record("minimumFractionDigits", f.minimumFractionDigits)
    r.record("string", f.string(from: 0.5))
}
