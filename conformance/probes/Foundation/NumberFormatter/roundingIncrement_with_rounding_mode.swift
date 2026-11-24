// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_with_rounding_mode(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.roundingIncrement = 0.25
    f.roundingMode = .ceiling
    let up = f.string(from: 1.01)
    f.roundingMode = .floor
    let down = f.string(from: 1.24)
    r.record("strings", [up, down])
}
