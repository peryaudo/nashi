// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_with_rounding_mode_down(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.roundingIncrement = 0.1
    f.roundingMode = .down
    r.record("strings", [0.19, -0.19, 2.99].map { f.string(from: NSNumber(value: $0)) })
}
