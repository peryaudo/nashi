// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_roundingMode_halfDown_integers_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.maximumFractionDigits = 0
    f.roundingMode = .halfDown
    r.record("strings", [0.5, 1.5, 2.5, -0.5, -1.5, -2.5, 2.01, -2.01].map { f.string(from: NSNumber(value: $0)) })
}
