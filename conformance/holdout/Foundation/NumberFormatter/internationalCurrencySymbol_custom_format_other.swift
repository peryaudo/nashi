// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_internationalCurrencySymbol_custom_format_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyISOCode
    f.internationalCurrencySymbol = "CAD"
    r.record("readBack", f.internationalCurrencySymbol)
    r.record("string", f.string(from: 0.5))
}
