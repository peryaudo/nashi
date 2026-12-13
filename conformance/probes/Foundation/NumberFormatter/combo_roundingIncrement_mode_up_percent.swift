// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingIncrement_mode_up_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.roundingIncrement = 0.05
    f.roundingMode = .up
    r.record("strings", [0.31, 0.5, -0.31].map { f.string(from: NSNumber(value: $0)) })
}
