// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_negativeFormat_brackets_currency_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.negativeFormat = "(#,##0.00\u{00A0}\u{00A4})"
    r.record("string", f.string(from: -1234.5))
    r.record("parsed", f.number(from: "(1.234,50\u{00A0}\u{20AC})")?.doubleValue)
}
