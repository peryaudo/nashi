// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_allowsFloats_false_currency_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.allowsFloats = false
    r.record("whole", f.number(from: "12\u{00A0}\u{20AC}")?.doubleValue)
    r.record("fraction", f.number(from: "12,5\u{00A0}\u{20AC}")?.doubleValue)
}
