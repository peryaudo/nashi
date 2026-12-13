// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingIncrement_before_mode_order(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.roundingMode = .ceiling
    f.maximumFractionDigits = 1
    f.roundingIncrement = 0.5
    r.record("strings", [1.01, 1.51, -1.01].map { f.string(from: NSNumber(value: $0)) })
}
