// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_currencyPlural_en_US_values(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyPlural
    r.record("strings", [1, 2, 0, 1.5, -3].map { f.string(from: NSNumber(value: $0)) })
}
