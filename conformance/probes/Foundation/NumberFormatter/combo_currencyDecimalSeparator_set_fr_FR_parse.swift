// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_currencyDecimalSeparator_set_fr_FR_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currency
    f.currencyDecimalSeparator = "."
    r.record("string", f.string(from: 1234.5))
    r.record("parsed", f.number(from: "5.25\u{00A0}\u{20AC}")?.doubleValue)
}
