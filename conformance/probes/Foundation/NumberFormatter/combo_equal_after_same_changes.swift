// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_equal_after_same_changes(_ r: Recorder) {
    let a = NumberFormatter()
    let b = NumberFormatter()
    for f in [a, b] {
        f.locale = Locale(identifier: "fr_FR")
        f.numberStyle = .percent
        f.maximumFractionDigits = 2
    }
    r.record("equal", a == b)
    b.roundingMode = .up
    r.record("afterChange", a == b)
}
