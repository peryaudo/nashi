// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_formatWidth_width_before_character(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.formatWidth = 10
    f.paddingCharacter = "~"
    r.record("strings", [12.5, -3.0].map { f.string(from: NSNumber(value: $0)) })
}
