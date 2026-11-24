// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalSeparator_currency_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.decimalSeparator = ";"
    r.record("currencyDecimalSeparator", f.currencyDecimalSeparator)
    r.record("string", f.string(from: 1234.5))
}
