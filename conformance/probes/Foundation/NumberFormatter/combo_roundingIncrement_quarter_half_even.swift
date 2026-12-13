// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingIncrement_quarter_half_even(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.roundingIncrement = 0.25
    f.roundingMode = .halfEven
    r.record("strings", [0.12, 0.125, 0.13, 0.375, -0.62].map { f.string(from: NSNumber(value: $0)) })
}
