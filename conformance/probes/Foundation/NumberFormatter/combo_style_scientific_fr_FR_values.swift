// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_scientific_fr_FR_values(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .scientific
    r.record("strings", [1.0, 123456.0, -0.000321].map { f.string(from: NSNumber(value: $0)) })
}
