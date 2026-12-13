// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingMode_set_before_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.roundingMode = .halfDown
    f.numberStyle = .decimal
    r.record("mode", f.roundingMode == .halfDown)
    r.record("strings", [2.675, 2.665, 1.005].map { f.string(from: NSNumber(value: $0)) })
}
