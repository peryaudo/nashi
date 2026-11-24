// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSeparator_currency_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.groupingSeparator = "_"
    r.record("currencyGroupingSeparator", f.currencyGroupingSeparator)
    r.record("string", f.string(from: 1234567.5))
}
