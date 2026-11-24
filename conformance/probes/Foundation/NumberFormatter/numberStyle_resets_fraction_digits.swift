// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_resets_fraction_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumFractionDigits = 5
    f.numberStyle = .decimal
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("string", f.string(from: 1.23456789))
}
