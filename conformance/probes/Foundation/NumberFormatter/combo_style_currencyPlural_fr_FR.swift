// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_currencyPlural_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currencyPlural
    r.record("strings", [1, 2, 1.5].map { f.string(from: NSNumber(value: $0)) })
}
