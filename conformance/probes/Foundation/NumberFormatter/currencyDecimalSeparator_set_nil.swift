// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyDecimalSeparator_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencyDecimalSeparator = ";"
    f.currencyDecimalSeparator = nil
    r.record("readBack", f.currencyDecimalSeparator)
    r.record("string", f.string(from: 1234.5))
}
