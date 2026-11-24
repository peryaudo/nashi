// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_copy_keeps_configuration_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.minimumFractionDigits = 1
    f.roundingMode = .down
    let copy = f.copy() as? NumberFormatter
    r.record("isDown", copy?.roundingMode == .down)
    r.record("string", copy?.string(from: 0.12399))
}
