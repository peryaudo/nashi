// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingMode_halfDown_percent_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    f.roundingMode = .halfDown
    r.record("strings", [0.125, 0.135, -0.125, 0.5, 0.0049, -0.0051].map { f.string(from: NSNumber(value: $0)) })
}
