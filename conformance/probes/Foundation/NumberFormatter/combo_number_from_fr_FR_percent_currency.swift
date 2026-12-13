// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_number_from_fr_FR_percent_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .percent
    r.record("percent", f.number(from: "12,5\u{202F}%")?.doubleValue)
    r.record("nbsp", f.number(from: "12,5\u{00A0}%")?.doubleValue)
    f.numberStyle = .currency
    r.record("currency", f.number(from: "9,99\u{00A0}\u{20AC}")?.doubleValue)
    r.record("noSymbol", f.number(from: "9,99")?.doubleValue)
}
