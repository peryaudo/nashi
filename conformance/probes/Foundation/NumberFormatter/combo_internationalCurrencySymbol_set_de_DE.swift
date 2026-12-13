// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_internationalCurrencySymbol_set_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currencyISOCode
    f.internationalCurrencySymbol = "NOK"
    r.record("string", f.string(from: -1234.5))
    r.record("code", f.currencyCode)
}
