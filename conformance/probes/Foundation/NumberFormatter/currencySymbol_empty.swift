// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencySymbol_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencySymbol = ""
    r.record("readBack", f.currencySymbol)
    r.record("string", f.string(from: 1234.5))
}
