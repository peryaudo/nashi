// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencySymbol_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencySymbol = "Fr."
    f.currencySymbol = nil
    r.record("readBack", f.currencySymbol)
    r.record("string", f.string(from: 1234.5))
}
