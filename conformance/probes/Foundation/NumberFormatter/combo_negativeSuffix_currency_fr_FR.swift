// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_negativeSuffix_currency_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currency
    f.negativeSuffix = " DEBIT"
    r.record("string", f.string(from: -45.5))
    r.record("positive", f.string(from: 45.5))
}
