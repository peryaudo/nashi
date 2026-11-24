// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_finer_than_fraction_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.roundingIncrement = 0.05
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("string", f.string(from: 1.23))
}
