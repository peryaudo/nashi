// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_spellOut_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .spellOut
    r.record("strings", [0, 71, 99, 1.5, -4].map { f.string(from: NSNumber(value: $0)) })
}
