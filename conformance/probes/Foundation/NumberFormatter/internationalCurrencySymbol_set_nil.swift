// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_internationalCurrencySymbol_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyISOCode
    f.internationalCurrencySymbol = "XTS"
    f.internationalCurrencySymbol = nil
    r.record("readBack", f.internationalCurrencySymbol)
    r.record("string", f.string(from: 99.5))
}
