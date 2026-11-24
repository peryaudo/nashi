// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_reset_by_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.roundingIncrement = 0.5
    f.numberStyle = .decimal
    r.record("readBack", f.roundingIncrement?.doubleValue)
    r.record("string", f.string(from: 1.3))
}
