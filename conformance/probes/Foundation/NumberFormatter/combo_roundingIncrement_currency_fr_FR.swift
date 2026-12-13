// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingIncrement_currency_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currency
    f.roundingIncrement = 0.05
    r.record("strings", [1.02, 1.03, 1.025, 7.99].map { f.string(from: NSNumber(value: $0)) })
}
