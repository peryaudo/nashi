// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_fraction_digits_three(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencyCode = "KWD"
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("string", f.string(from: 1234.5))
}
