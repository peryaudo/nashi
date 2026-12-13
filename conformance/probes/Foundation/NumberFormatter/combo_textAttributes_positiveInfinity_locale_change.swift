// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_textAttributes_positiveInfinity_locale_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.textAttributesForPositiveInfinity = ["k": "v"]
    f.locale = Locale(identifier: "de_DE")
    r.record("value", f.textAttributesForPositiveInfinity?["k"] as? String)
    r.record("string", f.string(from: NSNumber(value: Double.infinity)))
}
